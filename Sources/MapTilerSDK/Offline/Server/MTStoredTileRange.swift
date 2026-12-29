//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Foundation

// Zoom range and geographic bounds of the tiles a pack stores for one source.
//
// The offline style advertises these on each local source so the map never requests tiles
// the pack does not have, which would fail to load (raster tiles report an image error).
internal struct MTStoredTileRange: Equatable {
    internal let minZoom: Int
    internal let maxZoom: Int

    /// West, south, east, north in degrees.
    internal let bounds: [Double]

    /// The extension the tiles are stored with (e.g. `pbf`, `jpg`, `webp`). The offline style requests tiles
    /// with this extension, so it always matches the files on disk.
    internal var extensionName: String?

    /// Scans the `<sourceId>/<z>/<x>/<y>.<ext>` tree under `tilesDirectory`.
    ///
    /// Returns the stored range per source id; sources without tiles are left out.
    internal static func scan(tilesDirectory: URL) -> [String: MTStoredTileRange] {
        var ranges = [String: MTStoredTileRange]()
        for sourceDirectory in subdirectories(of: tilesDirectory) {
            if let range = scanSource(sourceDirectory) {
                ranges[sourceDirectory.lastPathComponent] = range
            }
        }
        return ranges
    }

    /// The extension of the tiles stored for one source, or nil if the source has no tiles.
    internal static func storedExtension(tilesDirectory: URL, sourceId: String) -> String? {
        scanSource(tilesDirectory.appendingPathComponent(sourceId, isDirectory: true))?.extensionName
    }

    private static func scanSource(_ sourceDirectory: URL) -> MTStoredTileRange? {
        let zoomDirectories = subdirectories(of: sourceDirectory).compactMap { directory in
            Int(directory.lastPathComponent).map { ($0, directory) }
        }

        // Bounds combine all stored zooms. Empty (204) tiles are not stored, so the deepest zoom alone can
        // miss parts of the region that shallower zooms cover, and the map would not request them at any zoom.
        var minZoom = Int.max
        var maxZoom = Int.min
        var west = Double.infinity
        var south = Double.infinity
        var east = -Double.infinity
        var north = -Double.infinity
        var extensionCounts = [String: Int]()
        for (zoom, zoomDirectory) in zoomDirectories {
            guard let tiles = scanZoom(zoomDirectory, extensionCounts: &extensionCounts) else { continue }
            minZoom = min(minZoom, zoom)
            maxZoom = max(maxZoom, zoom)
            west = min(west, tileEdgeLongitude(tiles.x.lowerBound, zoom: zoom))
            south = min(south, tileEdgeLatitude(tiles.y.upperBound + 1, zoom: zoom))
            east = max(east, tileEdgeLongitude(tiles.x.upperBound + 1, zoom: zoom))
            north = max(north, tileEdgeLatitude(tiles.y.lowerBound, zoom: zoom))
        }
        guard minZoom != Int.max else { return nil }

        return MTStoredTileRange(
            minZoom: minZoom,
            maxZoom: maxZoom,
            bounds: [west, south, east, north],
            extensionName: extensionCounts.max { $0.value < $1.value }?.key
        )
    }

    // The x and y range of the tiles stored for one zoom, or nil if it has none.
    private static func scanZoom(
        _ zoomDirectory: URL,
        extensionCounts: inout [String: Int]
    ) -> (x: ClosedRange<Int>, y: ClosedRange<Int>)? {
        var minX = Int.max
        var maxX = Int.min
        var minY = Int.max
        var maxY = Int.min
        for xDirectory in subdirectories(of: zoomDirectory) {
            guard let x = Int(xDirectory.lastPathComponent) else { continue }
            let tiles = (try? FileManager.default.contentsOfDirectory(atPath: xDirectory.path)) ?? []
            for tile in tiles {
                guard let y = Int((tile as NSString).deletingPathExtension) else { continue }
                extensionCounts[(tile as NSString).pathExtension, default: 0] += 1
                minX = min(minX, x)
                maxX = max(maxX, x)
                minY = min(minY, y)
                maxY = max(maxY, y)
            }
        }
        guard minX != Int.max else { return nil }
        return (minX...maxX, minY...maxY)
    }

    private static func subdirectories(of directory: URL) -> [URL] {
        let contents = (try? FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.isDirectoryKey]
        )) ?? []
        return contents.filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true }
    }

    private static func tileEdgeLongitude(_ x: Int, zoom: Int) -> Double {
        return Double(x) / Double(1 << zoom) * 360.0 - 180.0
    }

    private static func tileEdgeLatitude(_ y: Int, zoom: Int) -> Double {
        return atan(sinh(.pi * (1.0 - 2.0 * Double(y) / Double(1 << zoom)))) * 180.0 / .pi
    }
}
