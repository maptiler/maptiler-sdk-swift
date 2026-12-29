import Foundation

/// Delegate protocol for receiving offline download events.
public protocol MTOfflineDownloadDelegate: AnyObject, Sendable {
    /// Called when the pack's state changes.
    /// - Parameters:
    ///   - pack: The ID of the offline pack.
    ///   - state: The new state of the pack.
    func offlinePack(_ pack: String, didChangeState state: MTOfflinePackState)

    /// Called when the pack's download progress updates.
    /// - Parameters:
    ///   - pack: The ID of the offline pack.
    ///   - progress: The current progress of the download.
    func offlinePack(_ pack: String, didUpdateProgress progress: MTOfflinePackProgress)

    /// Called when a single resource download fails.
    /// - Parameters:
    ///   - pack: The ID of the offline pack.
    ///   - error: The error that occurred.
    ///   - context: The context of the failure (e.g. URL).
    func offlinePack(_ pack: String, didFailResource error: MTOfflineError, context: MTOfflineContext)

    /// Called when a single resource download succeeds.
    /// - Parameters:
    ///   - pack: The ID of the offline pack.
    ///   - context: The context of the success (e.g. URL).
    func offlinePack(_ pack: String, didSucceedResource context: MTOfflineContext)
}

// A protocol representing an asset to be downloaded
internal protocol MTDownloadTask: Sendable {
    var id: String { get }
    var destinationURL: URL? { get }

    func execute() async throws
}

// An actor responsible for managing offline downloads
// The outcome of a download run. A pack is complete only when every task succeeded or was already on disk.
internal struct MTDownloadSummary: Sendable, Equatable {
    internal var succeeded = 0
    internal var skipped = 0
    internal var failed = 0

    internal var processed: Int {
        succeeded + skipped
    }
}

internal actor MTOfflineDownloader {
    internal let maxInFlight: Int
    private var isPackCancelled: Bool = false
    private weak var delegate: MTOfflineDownloadDelegate?
    private var packId = ""

    // Incremented by each download. A run replaced by a newer one (e.g. pause, then resume) stops, and its late
    // results are dropped so they don't reach the newer run.
    private var currentRun = 0

    // Track active child tasks by their asset ID
    private var activeTasks: [String: Task<(String, Error?), Never>] = [:]

    // Initializes a new downloader.
    internal init(maxInFlight: Int = 5, delegate: MTOfflineDownloadDelegate? = nil) {
        precondition(maxInFlight > 0, "maxInFlight must be greater than 0")
        self.maxInFlight = maxInFlight
        self.delegate = delegate
    }

    internal func setDelegate(_ delegate: MTOfflineDownloadDelegate?, packId: String = "") {
        self.delegate = delegate
        self.packId = packId
    }

    // Downloads the tasks and returns how many succeeded, were already on disk, or failed.
    // Throws `CancellationError` if the download was cancelled.
    @discardableResult
    internal func download(
        _ tasks: [any MTDownloadTask],
        packURL: URL? = nil,
        progressHandler: (@Sendable (_ completed: Int, _ skipped: Int) -> Void)? = nil
    ) async throws -> MTDownloadSummary {
        let run = await prepareForDownload(packURL: packURL)

        let (pendingTasks, skippedCount) = filterPendingTasks(tasks)
        progressHandler?(0, skippedCount)

        guard !pendingTasks.isEmpty else { return MTDownloadSummary(skipped: skippedCount) }

        var summary = try await withThrowingTaskGroup(
            of: (String, Error?).self,
            returning: MTDownloadSummary.self
        ) { group in
            var activeCount = 0
            var iterator = pendingTasks.makeIterator()

            fillInitialTasks(&iterator, activeCount: &activeCount, run: run, in: &group)
            return try await processResults(
                &group,
                iterator: &iterator,
                activeCount: &activeCount,
                run: run,
                progressHandler: progressHandler
            )
        }
        summary.skipped = skippedCount

        if isCancelled(run) {
            throw CancellationError()
        }
        return summary
    }

    // Starts a new run and returns it.
    private func prepareForDownload(packURL: URL?) async -> Int {
        currentRun += 1
        let run = currentRun
        isPackCancelled = false
        activeTasks.removeAll()

        if let packURL = packURL {
            await MTOfflineStorage.cleanStaleTempFiles(for: packURL)
        } else {
            await MTOfflineStorage.cleanStaleTempFiles()
        }
        return run
    }

    private func isCancelled(_ run: Int) -> Bool {
        isPackCancelled || run != currentRun || Task.isCancelled
    }

    private func filterPendingTasks(_ tasks: [any MTDownloadTask]) -> (pending: [any MTDownloadTask], skipped: Int) {
        var pendingTasks: [any MTDownloadTask] = []
        var skippedCount = 0
        for task in tasks {
            if let destinationURL = task.destinationURL, MTOfflineStorage.isFileVerified(at: destinationURL) {
                skippedCount += 1
            } else {
                pendingTasks.append(task)
            }
        }
        return (pendingTasks, skippedCount)
    }

    private func fillInitialTasks(
        _ iterator: inout IndexingIterator<[any MTDownloadTask]>,
        activeCount: inout Int,
        run: Int,
        in group: inout ThrowingTaskGroup<(String, Error?), Error>
    ) {
        while activeCount < maxInFlight, let nextTask = iterator.next() {
            guard !isCancelled(run) else { break }
            activeCount += 1
            startChildTask(for: nextTask, in: &group)
        }
    }

    private func processResults(
        _ group: inout ThrowingTaskGroup<(String, Error?), Error>,
        iterator: inout IndexingIterator<[any MTDownloadTask]>,
        activeCount: inout Int,
        run: Int,
        progressHandler: (@Sendable (_ completed: Int, _ skipped: Int) -> Void)?
    ) async throws -> MTDownloadSummary {
        var summary = MTDownloadSummary()
        while let result = try await group.next() {
            activeCount -= 1

            // A newer run replaced this one: its tasks may share asset ids, so leave its state untouched.
            guard run == currentRun else {
                group.cancelAll()
                continue
            }
            activeTasks.removeValue(forKey: result.0)

            try handleTaskResult(result, summary: &summary, progressHandler: progressHandler)

            if isCancelled(run) {
                group.cancelAll()
                // We don't start new tasks if cancelled
            } else if let nextTask = iterator.next() {
                activeCount += 1
                startChildTask(for: nextTask, in: &group)
            }
        }
        return summary
    }

    private func handleTaskResult(
        _ result: (String, Error?),
        summary: inout MTDownloadSummary,
        progressHandler: (@Sendable (_ completed: Int, _ skipped: Int) -> Void)?
    ) throws {
        if let error = result.1 {
            if error is CancellationError {
                throw error
            }

            summary.failed += 1
            if let offlineError = error as? MTOfflineError {
                let context = MTOfflineContext(url: URL(string: result.0) ?? URL(string: "about:blank")!)
                delegate?.offlinePack(packId, didFailResource: offlineError, context: context)
            }
        } else {
            summary.succeeded += 1
            let context = MTOfflineContext(url: URL(string: result.0) ?? URL(string: "about:blank")!)
            delegate?.offlinePack(packId, didSucceedResource: context)
            progressHandler?(1, 0)
        }
    }

    private func startChildTask(
        for assetTask: any MTDownloadTask,
        in group: inout ThrowingTaskGroup<(String, Error?), Error>
    ) {
        let childTask = Task.detached { () -> (String, Error?) in
            if Task.isCancelled {
                return (assetTask.id, CancellationError())
            }

            do {
                try await assetTask.execute()
                return (assetTask.id, nil)
            } catch is CancellationError {
                return (assetTask.id, CancellationError())
            } catch {
                return (assetTask.id, error)
            }
        }

        activeTasks[assetTask.id] = childTask

        group.addTask {
            await withTaskCancellationHandler {
                await childTask.value
            } onCancel: {
                childTask.cancel()
            }
        }
    }

    // Cancels the ongoing download process
    internal func cancel() {
        isPackCancelled = true
        for task in activeTasks.values {
            task.cancel()
        }
    }

    // Cancels a specific asset
    internal func cancelAsset(id: String) {
        if let task = activeTasks[id] {
            task.cancel()
            activeTasks.removeValue(forKey: id)
        }
    }
}
