//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Foundation
import Testing
@testable import MapTilerSDK

@Suite("Offline tile format")
struct MTOfflineTileFormatTests {
    private static let jpegHeader: [UInt8] = [0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01]

    private func source(
        _ id: String,
        type: MTSourceType,
        template: String,
        format: String? = nil
    ) -> MTOfflineSourceMetadata {
        MTOfflineSourceMetadata(id: id, type: type, tileURLTemplate: template, minZoom: 0, maxZoom: 14, format: format)
    }

    @Test func extensionComesFromTileJSONFormat() {
        // MapTiler TileJSON templates have no extension; the format field tells the tile type.
        let satellite = source("satellite", type: .raster, template: "https://api.maptiler.com/tiles/satellite-v2/{z}/{x}/{y}?key=K", format: "jpg")
        let terrain = source("terrain", type: .rasterDEM, template: "https://api.maptiler.com/tiles/terrain-rgb-v2/{z}/{x}/{y}?key=K", format: "webp")
        let vector = source("v3", type: .vector, template: "https://api.maptiler.com/tiles/v3/{z}/{x}/{y}?key=K", format: "pbf")

        #expect(MTOfflineResourcePlan.tileExtension(for: satellite) == "jpg")
        #expect(MTOfflineResourcePlan.tileExtension(for: terrain) == "webp")
        #expect(MTOfflineResourcePlan.tileExtension(for: vector) == "pbf")
    }

    @Test func extensionFallsBackToTemplateThenSourceType() {
        let jpeg = source("a", type: .raster, template: "https://t/{z}/{x}/{y}.jpeg?key=K")
        let png = source("b", type: .raster, template: "https://t/{z}/{x}/{y}.png")
        let raster = source("c", type: .raster, template: "https://t/{z}/{x}/{y}")
        let dem = source("d", type: .rasterDEM, template: "https://t/{z}/{x}/{y}")
        let vector = source("e", type: .vector, template: "https://t/{z}/{x}/{y}")

        #expect(MTOfflineResourcePlan.tileExtension(for: jpeg) == "jpg")
        #expect(MTOfflineResourcePlan.tileExtension(for: png) == "png")
        #expect(MTOfflineResourcePlan.tileExtension(for: raster) == "png")
        #expect(MTOfflineResourcePlan.tileExtension(for: dem) == "webp")
        #expect(MTOfflineResourcePlan.tileExtension(for: vector) == "pbf")
    }

    @Test func tileJSONDecodesFormat() throws {
        let json = #"{"tiles":["https://api.maptiler.com/tiles/satellite-v2/{z}/{x}/{y}?key=K"],"format":"jpg"}"#
        let tileJSON = try JSONDecoder().decode(MTTileJSON.self, from: Data(json.utf8))
        #expect(tileJSON.format == "jpg")
    }

    @Test func manifestStoresTilesWithFormatExtensionAndWithoutKey() throws {
        let metadata = MTOfflineStyleMetadata(
            styleURL: "https://api.maptiler.com/maps/satellite/style.json?key=K",
            sources: [
                source("satellite", type: .raster, template: "https://api.maptiler.com/tiles/satellite-v2/{z}/{x}/{y}?key=K&mtsid=S", format: "jpg")
            ],
            glyphsTemplate: "https://api.maptiler.com/fonts/{fontstack}/{range}.pbf?key=K",
            fontStacks: [["Noto Sans Regular"]],
            sprites: [MTOfflineSpriteMetadata(id: "default", url: "https://api.maptiler.com/maps/satellite/sprite?key=K")]
        )
        let region = MTOfflineRegionDefinition(
            bbox: MTBoundingBox(minLon: 8.5, minLat: 47.3, maxLon: 8.6, maxLat: 47.4),
            minZoom: 0,
            maxZoom: 0,
            referenceStyle: .satellite,
            glyphRanges: .custom([0])
        )
        let plan = try MTOfflineResourcePlan(definition: region, metadata: metadata)

        let tile = try #require(plan.tileResources(apiKey: "K").first)
        #expect(tile.destinationPath == "tiles/satellite/0/0/0.jpg")
        #expect(tile.url.absoluteString == "https://api.maptiler.com/tiles/satellite-v2/0/0/0")

        let resources = plan.tileResources(apiKey: "K") + plan.glyphResources(apiKey: "K")
            + plan.spriteResources(apiKey: "K")
        #expect(!resources.isEmpty)
        #expect(resources.allSatisfy { !$0.url.absoluteString.contains("key=") })
    }

    @Test func storedRangeRecordsTileExtension() throws {
        let tilesDirectory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: tilesDirectory) }
        let tileDir = tilesDirectory.appendingPathComponent("satellite/14/8579")
        try FileManager.default.createDirectory(at: tileDir, withIntermediateDirectories: true)
        try Data(Self.jpegHeader).write(to: tileDir.appendingPathComponent("5736.jpg"))

        let range = try #require(MTStoredTileRange.scan(tilesDirectory: tilesDirectory)["satellite"])
        #expect(range.extensionName == "jpg")
        #expect(MTStoredTileRange.storedExtension(tilesDirectory: tilesDirectory, sourceId: "satellite") == "jpg")
        #expect(MTStoredTileRange.storedExtension(tilesDirectory: tilesDirectory, sourceId: "missing") == nil)
    }

    @Test func styleRequestsTilesWithStoredExtension() {
        let style: [String: Any] = [
            "sources": [
                "satellite": ["type": "raster", "url": "https://api.maptiler.com/tiles/satellite-v2/tiles.json"],
                "terrain": ["type": "raster-dem", "url": "https://api.maptiler.com/tiles/terrain-rgb-v2/tiles.json"]
            ]
        ]
        // A pack downloaded before the format was detected stores raster tiles as `.pbf`.
        let stored = [
            "satellite": MTStoredTileRange(minZoom: 13, maxZoom: 14, bounds: [8.5, 47.3, 8.6, 47.4], extensionName: "pbf"),
            "terrain": MTStoredTileRange(minZoom: 13, maxZoom: 14, bounds: [8.5, 47.3, 8.6, 47.4], extensionName: "webp")
        ]
        let transformed = MTStyleProcessor(baseURL: "http://127.0.0.1:1/t", packName: "p")
            .transform(style: style, storedTiles: stored)
        let sources = transformed["sources"] as? [String: [String: Any]]

        #expect((sources?["satellite"]?["tiles"] as? [String])?.first?.hasSuffix("{y}.pbf") == true)
        #expect((sources?["terrain"]?["tiles"] as? [String])?.first?.hasSuffix("{y}.webp") == true)
    }

    @Test func routerServesTileStoredWithOtherExtension() throws {
        let rootDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: rootDir) }
        let tileDir = rootDir.appendingPathComponent("p/tiles/satellite/14/8579")
        try FileManager.default.createDirectory(at: tileDir, withIntermediateDirectories: true)
        let tileURL = tileDir.appendingPathComponent("5736.pbf")
        try Data(Self.jpegHeader).write(to: tileURL)

        let result = MTOfflineRouter(rootDirectory: rootDir).resolve(path: "/offline/p/tiles/satellite/14/8579/5736.jpg")
        #expect(result?.url.lastPathComponent == "5736.pbf")
        #expect(result?.mimeType == "image/jpeg")
    }
}
