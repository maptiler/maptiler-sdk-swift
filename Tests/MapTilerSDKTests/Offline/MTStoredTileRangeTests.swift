//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Testing
import Foundation
@testable import MapTilerSDK

@Suite("MTStoredTileRange Tests")
struct MTStoredTileRangeTests {
    private func makeTilesDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
            .appendingPathComponent("tiles", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    private func addTile(_ tilesDirectory: URL, source: String, z: Int, x: Int, y: Int, ext: String) throws {
        let directory = tilesDirectory.appendingPathComponent("\(source)/\(z)/\(x)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data([1]).write(to: directory.appendingPathComponent("\(y).\(ext)"))
    }

    @Test("Scan returns zoom range and bounds of the stored tiles")
    func testScanReturnsRangeAndBounds() throws {
        let tilesDirectory = try makeTilesDirectory()
        defer { try? FileManager.default.removeItem(at: tilesDirectory.deletingLastPathComponent()) }
        try addTile(tilesDirectory, source: "terrain", z: 2, x: 1, y: 1, ext: "webp")
        try addTile(tilesDirectory, source: "terrain", z: 2, x: 2, y: 2, ext: "webp")
        try addTile(tilesDirectory, source: "terrain", z: 3, x: 2, y: 2, ext: "webp")
        try addTile(tilesDirectory, source: "terrain", z: 3, x: 5, y: 5, ext: "webp")

        let range = try #require(MTStoredTileRange.scan(tilesDirectory: tilesDirectory)["terrain"])

        #expect(range.minZoom == 2)
        #expect(range.maxZoom == 3)
        // Tiles x 1...2 and y 1...2 at zoom 2 span longitudes -90...90 and the latitudes between them.
        #expect(abs(range.bounds[0] - -90.0) < 1e-9)
        #expect(abs(range.bounds[1] - -66.51326044311186) < 1e-9)
        #expect(abs(range.bounds[2] - 90.0) < 1e-9)
        #expect(abs(range.bounds[3] - 66.51326044311186) < 1e-9)
    }

    @Test("Scan bounds include areas only shallower zooms store")
    func testScanBoundsIncludeShallowerZooms() throws {
        let tilesDirectory = try makeTilesDirectory()
        defer { try? FileManager.default.removeItem(at: tilesDirectory.deletingLastPathComponent()) }
        // The deepest zoom stores only part of the area, e.g. because the rest returned empty (204) tiles.
        try addTile(tilesDirectory, source: "contours", z: 1, x: 0, y: 0, ext: "pbf")
        try addTile(tilesDirectory, source: "contours", z: 2, x: 1, y: 1, ext: "pbf")

        let range = try #require(MTStoredTileRange.scan(tilesDirectory: tilesDirectory)["contours"])

        // Tile 0/0 at zoom 1 spans longitudes -180...0 and latitudes 0...85.05.
        #expect(abs(range.bounds[0] - -180.0) < 1e-9)
        #expect(abs(range.bounds[1] - 0.0) < 1e-9)
        #expect(abs(range.bounds[2] - 0.0) < 1e-9)
        #expect(abs(range.bounds[3] - 85.0511287798066) < 1e-9)
    }

    @Test("Scan skips sources without tiles")
    func testScanSkipsEmptySources() throws {
        let tilesDirectory = try makeTilesDirectory()
        defer { try? FileManager.default.removeItem(at: tilesDirectory.deletingLastPathComponent()) }
        try FileManager.default.createDirectory(
            at: tilesDirectory.appendingPathComponent("empty/3", isDirectory: true),
            withIntermediateDirectories: true
        )

        #expect(MTStoredTileRange.scan(tilesDirectory: tilesDirectory)["empty"] == nil)
    }

    @Test("Transform limits the source to the stored tiles")
    func testTransformAppliesStoredRange() {
        let style: [String: Any] = [
            "sources": [
                "terrain-rgb": [
                    "type": "raster-dem",
                    "url": "https://api.maptiler.com/tiles/terrain-rgb-v2/tiles.json"
                ]
            ]
        ]
        let stored = MTStoredTileRange(minZoom: 9, maxZoom: 14, bounds: [-111.0, 44.0, -110.0, 45.0])

        let transformed = MTStyleProcessor(baseURL: "http://127.0.0.1:1", packName: "pack")
            .transform(style: style, maxZoom: 15, storedTiles: ["terrain-rgb": stored])
        let source = (transformed["sources"] as? [String: [String: Any]])?["terrain-rgb"]

        #expect(source?["minzoom"] as? Int == 9)
        #expect(source?["maxzoom"] as? Int == 14)
        #expect(source?["bounds"] as? [Double] == [-111.0, 44.0, -110.0, 45.0])
    }

    @Test("Transform without stored tiles falls back to the pack max zoom")
    func testTransformFallsBackToPackMaxZoom() {
        let style: [String: Any] = ["sources": ["v": ["type": "vector"]]]

        let transformed = MTStyleProcessor(baseURL: "http://127.0.0.1:1", packName: "pack")
            .transform(style: style, maxZoom: 15)
        let source = (transformed["sources"] as? [String: [String: Any]])?["v"]

        #expect(source?["maxzoom"] as? Int == 15)
        #expect(source?["minzoom"] == nil)
        #expect(source?["bounds"] == nil)
    }
}
