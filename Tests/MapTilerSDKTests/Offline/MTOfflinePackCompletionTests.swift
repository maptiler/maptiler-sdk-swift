//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Foundation
import Testing
@testable import MapTilerSDK

extension MTOfflineGlobalStorageTests {
    @Suite("MTOfflinePack completion")
    struct MTOfflinePackCompletionTests {
        private struct InstantTask: MTDownloadTask {
            let id: String
            let destinationURL: URL?
            var error: Error?

            func execute() async throws {
                if let error {
                    throw error
                }
            }
        }

        private func makePack() async throws -> MTOfflinePack {
            let region = MTOfflineRegionDefinition(
                bbox: MTBoundingBox(minLon: 0, minLat: 0, maxLon: 1, maxLat: 1),
                minZoom: 0,
                maxZoom: 0,
                referenceStyle: .base
            )
            return try await MTOfflinePack.createPack(region: region)
        }

        @Test("A pack whose resources are all on disk completes")
        func resumeOfCompletePackCompletes() async throws {
            let pack = try await makePack()
            defer { Task { try? await pack.remove() } }

            var tasks: [any MTDownloadTask] = []
            for index in 0..<50 {
                let url = MTOfflineStoragePaths.absoluteURL(for: pack.id, relativePath: "tiles/v/0/0/\(index).pbf")
                try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
                try Data([1]).write(to: url)
                tasks.append(InstantTask(id: "tile-\(index)", destinationURL: url))
            }

            // Every file is skipped, so the downloader returns before any progress update is applied.
            for _ in 0..<20 {
                try await pack.startDownload(tasks: tasks)
                #expect(await pack.state == .completed)
                #expect(await pack.progress.downloadedResources == 50)
            }
        }

        @Test("Instant downloads complete and progress never exceeds the total")
        func instantDownloadsComplete() async throws {
            let pack = try await makePack()
            defer { Task { try? await pack.remove() } }

            let tasks: [any MTDownloadTask] = (0..<300).map { InstantTask(id: "task-\($0)", destinationURL: nil) }
            for _ in 0..<10 {
                try await pack.startDownload(tasks: tasks)
                #expect(await pack.state == .completed)
            }

            // Progress updates still in flight when the run finished are ignored.
            try await Task.sleep(nanoseconds: 200_000_000)
            #expect(await pack.progress.downloadedResources == 300)
            #expect(await pack.progress.totalResources == 300)
        }

        @Test("A failed resource fails the pack")
        func failedResourceFailsPack() async throws {
            let pack = try await makePack()
            defer { Task { try? await pack.remove() } }

            var tasks: [any MTDownloadTask] = (0..<20).map { InstantTask(id: "task-\($0)", destinationURL: nil) }
            tasks.append(InstantTask(id: "broken", destinationURL: nil, error: MTOfflineError.badResponse(statusCode: 404)))

            try await pack.startDownload(tasks: tasks)
            #expect(await pack.state == .failed)
            #expect(await pack.progress.downloadedResources == 20)
        }

        @Test("Downloader summary counts outcomes")
        func downloaderSummary() async throws {
            let skippedURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try Data([1]).write(to: skippedURL)
            defer { try? FileManager.default.removeItem(at: skippedURL) }

            let tasks: [any MTDownloadTask] = [
                InstantTask(id: "ok", destinationURL: nil),
                InstantTask(id: "skipped", destinationURL: skippedURL),
                InstantTask(id: "failed", destinationURL: nil, error: MTOfflineError.badResponse(statusCode: 500))
            ]
            let summary = try await MTOfflineDownloader().download(tasks)
            #expect(summary == MTDownloadSummary(succeeded: 1, skipped: 1, failed: 1))
        }
    }
}
