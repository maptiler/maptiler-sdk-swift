import Foundation

// Centralizes path resolution for offline packs.
internal enum MTOfflineStoragePaths {

    // The root offline directory: `Library/Application Support/MapTilerSDK/Offline/`.
    //
    // iOS never purges Application Support, so packs stay available when the device runs low on space.
    // The directory is excluded from iCloud backup because packs can be downloaded again.
    // Packs stored in `Library/Caches` by earlier SDK versions are moved here on first access.
    internal static let rootDirectory: URL = MTOfflineStorageMigration.prepareRootDirectory()

    // The root offline directory used by SDK versions up to 3.0: `Library/Caches/MapTilerSDK/Offline/`.
    internal static var legacyRootDirectory: URL {
        let paths = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)
        return paths[0]
            .appendingPathComponent("MapTilerSDK", isDirectory: true)
            .appendingPathComponent("Offline", isDirectory: true)
    }

    // The persistent store for background download mappings.
    internal static var backgroundTaskMappingURL: URL {
        return rootDirectory.appendingPathComponent("background_tasks.json", isDirectory: false)
    }

    // The persistent store for packs whose background download had a failed resource.
    internal static var backgroundFailedPacksURL: URL {
        return rootDirectory.appendingPathComponent("background_failed_packs.json", isDirectory: false)
    }

    // The dedicated temporary directory for offline downloads.
    internal static var tempDirectory: URL {
        let tempDir = FileManager.default.temporaryDirectory
        return tempDir.appendingPathComponent("MTOfflineTemp", isDirectory: true)
    }

    // The root directory for a specific offline pack: `<rootDirectory>/<packID>/`
    internal static func packDirectory(for packID: String) -> URL {
        return rootDirectory.appendingPathComponent(packID, isDirectory: true)
    }

    // The manifest file path for a specific pack: `<rootDirectory>/<packID>/manifest.json`
    internal static func manifestURL(for packID: String) -> URL {
        return packDirectory(for: packID).appendingPathComponent("manifest.json", isDirectory: false)
    }

    // The metadata file path for a specific pack: `<rootDirectory>/<packID>/metadata.json`
    internal static func metadataURL(for packID: String) -> URL {
        return packDirectory(for: packID).appendingPathComponent("metadata.json", isDirectory: false)
    }

    // The index file path for a specific pack: `<rootDirectory>/<packID>/index.json`
    internal static func indexURL(for packID: String) -> URL {
        return packDirectory(for: packID).appendingPathComponent("index.json", isDirectory: false)
    }

    // The style file path for a specific pack: `<rootDirectory>/<packID>/style.json`
    internal static func styleURL(for packID: String) -> URL {
        return packDirectory(for: packID).appendingPathComponent("style.json", isDirectory: false)
    }

    // The sprite file path for a specific pack.
    // Example paths: `<rootDirectory>/<packID>/sprite.png` or `<rootDirectory>/<packID>/sprite@2x.json`
    internal static func spriteURL(for packID: String, scale: Int = 1, isJSON: Bool = false) -> URL {
        let suffix = scale > 1 ? "@\(scale)x" : ""
        let extensionName = isJSON ? "json" : "png"
        let fileName = "sprite\(suffix).\(extensionName)"
        return packDirectory(for: packID).appendingPathComponent(fileName, isDirectory: false)
    }

    // The glyph path for a specific pack, font stack, and range:
    // `<rootDirectory>/<packID>/glyphs/<fontstack>/<range>.pbf`
    internal static func glyphsURL(for packID: String, fontStack: String, range: String) -> URL {
        return packDirectory(for: packID)
            .appendingPathComponent("glyphs", isDirectory: true)
            .appendingPathComponent(fontStack, isDirectory: true)
            .appendingPathComponent("\(range).pbf", isDirectory: false)
    }

    // The tile path for a specific pack, source, and tile coordinates:
    // `<packDirectory>/tiles/<sourceId>/<z>/<x>/<y>.pbf`
    internal static func tileURL(for packID: String, sourceId: String, z: Int, x: Int, y: Int) -> URL {
        return packDirectory(for: packID)
            .appendingPathComponent("tiles", isDirectory: true)
            .appendingPathComponent(sourceId, isDirectory: true)
            .appendingPathComponent("\(z)", isDirectory: true)
            .appendingPathComponent("\(x)", isDirectory: true)
            .appendingPathComponent("\(y).pbf", isDirectory: false)
    }

    // Returns the absolute URL for a relative path within a specific pack's directory.
    internal static func absoluteURL(for packID: String, relativePath: String) -> URL {
        return packDirectory(for: packID).appendingPathComponent(relativePath)
    }
}
