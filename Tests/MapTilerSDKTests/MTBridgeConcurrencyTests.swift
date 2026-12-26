//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTBridgeConcurrencyTests.swift
//  MapTilerSDKTests
//

import Foundation
import Testing
@testable import MapTilerSDK

@Suite("Bridge Concurrency Tests")
struct MTBridgeConcurrencyTests {

    // Commands issued back to back must reach the web view in the order they were issued.
    @MainActor
    @Test("runCommand preserves issue order")
    func runCommandPreservesIssueOrder() async throws {
        let commandCount = 500
        let executor = OrderRecordingExecutor()
        let mapView = MTMapView(frame: .zero)
        mapView.bridge?.executor = executor

        await withCheckedContinuation { continuation in
            var completed = 0
            for index in 0..<commandCount {
                mapView.runCommand(IndexedCommand(index: index)) { _ in
                    completed += 1
                    if completed == commandCount {
                        continuation.resume()
                    }
                }
            }
        }

        #expect(executor.received == Array(0..<commandCount))
    }

    // destroy() detaches the executor while commands issued just before it are still in flight.
    @MainActor
    @Test("destroy while commands are in flight")
    func destroyWhileCommandsAreInFlight() async throws {
        for _ in 0..<20 {
            let mapView = MTMapView(frame: .zero)
            mapView.bridge?.executor = OrderRecordingExecutor()

            for index in 0..<50 {
                mapView.runCommand(IndexedCommand(index: index))
            }

            await Task.yield()
            mapView.destroy()
        }

        try await Task.sleep(nanoseconds: 100_000_000)
    }

    // deinit relies on UIKit deallocating views on the main thread. This pins that down,
    // so a platform change shows up here instead of as a trap in MainActor.assumeIsolated.
    @MainActor
    @Test("releasing the map view off the main thread still deinitializes on the main thread")
    func offMainReleaseDeinitializesOnMainThread() async throws {
        let deinitThread = DeinitThreadRecorder()
        let holder = MapViewHolder()
        weak var weakExecutor: WebViewExecutor?

        autoreleasepool {
            let mapView = ProbeMapView(frame: .zero, recorder: deinitThread)
            weakExecutor = mapView.bridge?.executor as? WebViewExecutor
            holder.mapView = mapView
        }

        #expect(weakExecutor != nil)

        await Task.detached {
            holder.mapView = nil
        }.value

        for _ in 0..<50 where deinitThread.ranOnMainThread == nil {
            try await Task.sleep(nanoseconds: 20_000_000)
        }

        #expect(deinitThread.ranOnMainThread == true)
        #expect(weakExecutor == nil)
    }
}

private struct IndexedCommand: MTCommand {
    let index: Int

    func toJS() -> JSString {
        "\(index)"
    }
}

@MainActor
private final class OrderRecordingExecutor: MTCommandExecutable {
    private(set) var received: [Int] = []

    func execute(_ command: MTCommand) async throws -> MTBridgeReturnType {
        if let command = command as? IndexedCommand {
            received.append(command.index)
        }

        // The web view answers asynchronously.
        await Task.yield()

        return .null
    }
}

private final class DeinitThreadRecorder: @unchecked Sendable {
    private let lock = NSLock()
    private var value: Bool?

    var ranOnMainThread: Bool? {
        lock.withLock { value }
    }

    func record(isMainThread: Bool) {
        lock.withLock { value = isMainThread }
    }
}

private final class MapViewHolder: @unchecked Sendable {
    private let lock = NSLock()
    private var storage: MTMapView?

    var mapView: MTMapView? {
        get { lock.withLock { storage } }
        set {
            // Release outside the lock so deinit does not run while holding it.
            let old = lock.withLock { () -> MTMapView? in
                let old = storage
                storage = newValue
                return old
            }
            _ = old
        }
    }
}

private final class ProbeMapView: MTMapView {
    private var recorder: DeinitThreadRecorder?

    convenience init(frame: CGRect, recorder: DeinitThreadRecorder) {
        self.init(frame: frame)
        self.recorder = recorder
    }

    deinit {
        recorder?.record(isMainThread: Thread.isMainThread)
    }
}
