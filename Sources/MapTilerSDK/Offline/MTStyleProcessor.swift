//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Foundation

// A utility responsible for transforming a map style dictionary to use local offline resources.
internal struct MTStyleProcessor {
    private let baseURL: String
    private let packName: String

    // Initializes a new style transformer.
    internal init(baseURL: String, packName: String) {
        self.baseURL = baseURL
        self.packName = packName
    }

    /// Transforms the given style dictionary into an offline-ready version.
    ///
    /// `storedTiles` holds the zoom range and bounds of the tiles stored per source; they take precedence
    /// over `maxZoom`.
    internal func transform(
        style: [String: Any],
        maxZoom: Int? = nil,
        isTerrainEnabled: Bool = false,
        storedTiles: [String: MTStoredTileRange] = [:]
    ) -> [String: Any] {
        let rasterId = "raster-dem"

        var transformed = style

        rewriteSprites(&transformed)
        rewriteGlyphs(&transformed)

        var purgedSourceIds = Set<String>()
        rewriteSources(
            &transformed,
            purgedSourceIds: &purgedSourceIds,
            maxZoom: maxZoom,
            storedTiles: storedTiles
        )
        rewriteLayers(&transformed, purgedSourceIds: purgedSourceIds)

        if isTerrainEnabled {
            var sources = transformed["sources"] as? [String: Any] ?? [:]

            // Find the ID of the first raster-dem source
            let rasterDemId = sources.first { _, value in
                if let sourceObj = value as? [String: Any], let type = sourceObj["type"] as? String {
                    return type == rasterId
                }
                return false
            }?.key ?? "maptiler-terrain"

            // Inject the source if it is missing (which happens if it wasn't in the original style.json)
            if sources[rasterDemId] == nil {
                let ext = storedTiles[rasterDemId]?.extensionName ?? "webp"
                let localURL = "\(baseURL)/offline/\(packName)/tiles/\(rasterDemId)/{z}/{x}/{y}.\(ext)"
                let sourceObj: [String: Any] = [
                    "type": rasterId,
                    "tiles": [localURL]
                ]

                sources[rasterDemId] = applyZoomRange(
                    to: sourceObj,
                    maxZoom: maxZoom,
                    storedTiles: storedTiles[rasterDemId]
                )
                transformed["sources"] = sources
            }

            transformed["terrain"] = [
                "source": rasterDemId,
                "exaggeration": 1.0
            ]
        }

        return transformed
    }

    private func rewriteSprites(_ transformed: inout [String: Any]) {
        guard let sprite = transformed["sprite"] else { return }

        if sprite is String {
            transformed["sprite"] = "\(baseURL)/offline/\(packName)/sprite"
        } else if let spriteArray = sprite as? [[String: Any]] {
            var updatedSprites = [[String: Any]]()
            for var spriteObj in spriteArray {
                let id = spriteObj["id"] as? String
                let suffix = (id == nil || id == "default") ? "" : "-\(id!)"
                spriteObj["url"] = "\(baseURL)/offline/\(packName)/sprite\(suffix)"
                updatedSprites.append(spriteObj)
            }
            transformed["sprite"] = updatedSprites
        }
    }

    private func rewriteGlyphs(_ transformed: inout [String: Any]) {
        if transformed["glyphs"] != nil {
            transformed["glyphs"] = "\(baseURL)/offline/\(packName)/glyphs/{fontstack}/{range}.pbf"
        }
    }

    private func rewriteSources(
        _ transformed: inout [String: Any],
        purgedSourceIds: inout Set<String>,
        maxZoom: Int?,
        storedTiles: [String: MTStoredTileRange]
    ) {
        guard var sources = transformed["sources"] as? [String: [String: Any]] else { return }

        let sourcesToPurge = ["maptiler_attribution"]
        for id in sourcesToPurge where sources.removeValue(forKey: id) != nil {
            purgedSourceIds.insert(id)
        }

        for (sourceId, source) in sources {
            sources[sourceId] = transformSource(
                sourceId: sourceId,
                source: source,
                maxZoom: maxZoom,
                storedTiles: storedTiles[sourceId]
            )
        }
        transformed["sources"] = sources
    }

    private func rewriteLayers(_ transformed: inout [String: Any], purgedSourceIds: Set<String>) {
        guard var layers = transformed["layers"] as? [[String: Any]] else { return }

        layers.removeAll { layer in
            if let sourceId = layer["source"] as? String {
                return purgedSourceIds.contains(sourceId)
            }
            return false
        }
        transformed["layers"] = layers
    }

    private func transformSource(
        sourceId: String,
        source: [String: Any],
        maxZoom: Int?,
        storedTiles: MTStoredTileRange?
    ) -> [String: Any] {
        var updatedSource = source

        // Only process vector and raster sources
        guard let type = updatedSource["type"] as? String,
            type == "vector" || type == "raster" || type == "raster-dem" else {
            return updatedSource
        }

        // Remove remote URL property as we are providing explicit tiles array
        updatedSource.removeValue(forKey: "url")

        // Remove scheme to ensure local XYZ storage is used correctly by the renderer
        updatedSource.removeValue(forKey: "scheme")

        // Request tiles with the extension they are stored with; guess only when the pack has none for the source.
        let ext = storedTiles?.extensionName ?? determineExtension(source: source)

        // Inject local tiles array with the 127.0.0.1 template
        updatedSource["tiles"] = [
            "\(baseURL)/offline/\(packName)/tiles/\(sourceId)/{z}/{x}/{y}.\(ext)"
        ]

        return applyZoomRange(to: updatedSource, maxZoom: maxZoom, storedTiles: storedTiles)
    }

    // Limits the source to the stored tiles so the map engine overzooms them instead of requesting missing ones.
    // Without a stored range, falls back to the pack's max zoom.
    private func applyZoomRange(
        to source: [String: Any],
        maxZoom: Int?,
        storedTiles: MTStoredTileRange?
    ) -> [String: Any] {
        var updatedSource = source
        if let storedTiles {
            updatedSource["minzoom"] = storedTiles.minZoom
            updatedSource["maxzoom"] = storedTiles.maxZoom
            updatedSource["bounds"] = storedTiles.bounds
        } else if let maxZoom {
            updatedSource["maxzoom"] = maxZoom
        }
        return updatedSource
    }

    private func determineExtension(source: [String: Any]) -> String {
        guard let type = source["type"] as? String else { return "pbf" }

        if type == "vector" {
            return "pbf"
        }

        // For raster, try to find it in existing tiles array if present
        if let tiles = source["tiles"] as? [String], let firstTile = tiles.first {
            let lower = firstTile.lowercased()
            if lower.contains(".png") { return "png" }
            if lower.contains(".jpg") || lower.contains(".jpeg") { return "jpg" }
            if lower.contains(".webp") { return "webp" }
        }

        // Check source URL for hints about satellite or specific layers
        if let url = source["url"] as? String {
            let lower = url.lowercased()
            if lower.contains("satellite") {
                return "jpg" // MapTiler Satellite default format is JPG
            }

            // Terrain is in webp format
            if lower.contains("terrain") {
                return "webp"
            }
        }

        if type == "raster-dem" {
            return "webp"
        }

        // Default for standard raster layers
        return "png"
    }
}
