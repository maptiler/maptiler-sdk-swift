//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Foundation
import Testing
@testable import MapTilerSDK

@Suite("Offline storage migration")
struct MTOfflineStorageMigrationTests {
    private let fileManager = FileManager.default

    private func withDirectories(_ body: (_ legacyRoot: URL, _ root: URL) throws -> Void) throws {
        let base = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? fileManager.removeItem(at: base) }
        try body(
            base.appendingPathComponent("Caches/MapTilerSDK/Offline", isDirectory: true),
            base.appendingPathComponent("Application Support/MapTilerSDK/Offline", isDirectory: true)
        )
    }

    private func writePack(_ id: String, in root: URL, content: String = "{}") throws {
        let packDir = root.appendingPathComponent(id)
        try fileManager.createDirectory(at: packDir.appendingPathComponent("tiles/v/0/0"), withIntermediateDirectories: true)
        try Data(content.utf8).write(to: packDir.appendingPathComponent("metadata.json"))
        try Data([1]).write(to: packDir.appendingPathComponent("tiles/v/0/0/0.pbf"))
    }

    @Test func storesPacksInApplicationSupport() {
        #expect(MTOfflineStoragePaths.rootDirectory.path.hasSuffix("/Library/Application Support/MapTilerSDK/Offline"))
        #expect(MTOfflineStoragePaths.legacyRootDirectory.path.hasSuffix("/Library/Caches/MapTilerSDK/Offline"))
    }

    @Test func excludesStorageFromBackup() throws {
        _ = MTOfflineStoragePaths.rootDirectory
        let sdkDirectory = MTOfflineStoragePaths.rootDirectory.deletingLastPathComponent()
        let values = try sdkDirectory.resourceValues(forKeys: [.isExcludedFromBackupKey])
        #expect(values.isExcludedFromBackup == true)
    }

    @Test func movesLegacyDirectoryWhenRootIsMissing() throws {
        try withDirectories { legacyRoot, root in
            try writePack("A", in: legacyRoot)
            try Data("{}".utf8).write(to: legacyRoot.appendingPathComponent("background_tasks.json"))

            let result = MTOfflineStorageMigration.migrate(from: legacyRoot, to: root, fileManager: fileManager)

            #expect(result == root)
            #expect(fileManager.fileExists(atPath: root.appendingPathComponent("A/tiles/v/0/0/0.pbf").path))
            #expect(fileManager.fileExists(atPath: root.appendingPathComponent("background_tasks.json").path))
            #expect(!fileManager.fileExists(atPath: legacyRoot.path))
        }
    }

    @Test func mergesIntoExistingRootWithoutOverwriting() throws {
        try withDirectories { legacyRoot, root in
            try writePack("A", in: legacyRoot)
            try writePack("B", in: legacyRoot, content: "legacy")
            try writePack("B", in: root, content: "current")

            let result = MTOfflineStorageMigration.migrate(from: legacyRoot, to: root, fileManager: fileManager)

            #expect(result == root)
            #expect(fileManager.fileExists(atPath: root.appendingPathComponent("A/metadata.json").path))
            let current = try String(contentsOf: root.appendingPathComponent("B/metadata.json"), encoding: .utf8)
            #expect(current == "current")
            // The conflicting legacy pack is left in place, never deleted.
            #expect(fileManager.fileExists(atPath: legacyRoot.appendingPathComponent("B/metadata.json").path))
        }
    }

    @Test func isIdempotent() throws {
        try withDirectories { legacyRoot, root in
            try writePack("A", in: legacyRoot)
            _ = MTOfflineStorageMigration.migrate(from: legacyRoot, to: root, fileManager: fileManager)
            let result = MTOfflineStorageMigration.migrate(from: legacyRoot, to: root, fileManager: fileManager)

            #expect(result == root)
            #expect(fileManager.fileExists(atPath: root.appendingPathComponent("A/metadata.json").path))
        }
    }

    @Test func keepsRootWhenNothingToMigrate() throws {
        try withDirectories { legacyRoot, root in
            #expect(MTOfflineStorageMigration.migrate(from: legacyRoot, to: root, fileManager: fileManager) == root)
        }
    }
}
