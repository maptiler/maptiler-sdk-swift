//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTOfflineStorageMigration.swift
//  MapTilerSDK
//

import Foundation

// Prepares the offline root directory and moves packs from the legacy `Library/Caches` location into it.
//
// The legacy and new directories are in the same app container, so moving is a rename: it is atomic,
// copies no data and needs no free space. No pack is ever deleted; if a move fails, packs stay where they
// are and the move is retried on the next launch.
internal enum MTOfflineStorageMigration {

    // Creates `Library/Application Support/MapTilerSDK`, excludes it from backup and migrates legacy packs.
    // Returns the offline root directory to use.
    internal static func prepareRootDirectory(fileManager: FileManager = .default) -> URL {
        let sdkDirectory = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("MapTilerSDK", isDirectory: true)
        let root = sdkDirectory.appendingPathComponent("Offline", isDirectory: true)
        let legacyRoot = MTOfflineStoragePaths.legacyRootDirectory

        do {
            try fileManager.createDirectory(at: sdkDirectory, withIntermediateDirectories: true)
            try excludeFromBackup(sdkDirectory)
        } catch {
            MTLogger.log("Failed to prepare offline storage at \(sdkDirectory.path): \(error)", type: .error)
            return fileManager.fileExists(atPath: legacyRoot.path) ? legacyRoot : root
        }

        return migrate(from: legacyRoot, to: root, fileManager: fileManager)
    }

    // Moves the contents of `legacyRoot` into `root` and returns the directory to use.
    //
    // When `root` does not exist yet, the whole directory is moved at once, and `legacyRoot` is returned only
    // if that move fails. Otherwise each pack is moved separately, items already present in `root` are left in
    // place, and `root` is returned. A pack that could not be moved stays in `legacyRoot` and is moved on the
    // next launch.
    internal static func migrate(from legacyRoot: URL, to root: URL, fileManager: FileManager = .default) -> URL {
        guard fileManager.fileExists(atPath: legacyRoot.path) else {
            return root
        }

        do {
            if !fileManager.fileExists(atPath: root.path) {
                try fileManager.createDirectory(at: root.deletingLastPathComponent(), withIntermediateDirectories: true)
                try fileManager.moveItem(at: legacyRoot, to: root)
                MTLogger.log("Moved offline packs to \(root.path)", type: .info)
                return root
            }

            // A pack that fails to move does not stop the others.
            for item in try fileManager.contentsOfDirectory(at: legacyRoot, includingPropertiesForKeys: nil) {
                let destination = root.appendingPathComponent(item.lastPathComponent)
                guard !fileManager.fileExists(atPath: destination.path) else { continue }

                do {
                    try fileManager.moveItem(at: item, to: destination)
                } catch {
                    MTLogger.log("Failed to move offline pack item \(item.lastPathComponent): \(error)", type: .error)
                }
            }

            if (try? fileManager.contentsOfDirectory(atPath: legacyRoot.path).isEmpty) == true {
                try? fileManager.removeItem(at: legacyRoot)
            }
            MTLogger.log("Moved offline packs to \(root.path)", type: .info)
            return root
        } catch {
            MTLogger.log("Failed to move offline packs from \(legacyRoot.path): \(error)", type: .error)
            return fileManager.fileExists(atPath: root.path) ? root : legacyRoot
        }
    }

    private static func excludeFromBackup(_ directory: URL) throws {
        var directory = directory
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try directory.setResourceValues(values)
    }
}
