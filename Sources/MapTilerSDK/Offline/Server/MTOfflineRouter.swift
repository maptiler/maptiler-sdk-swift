//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTOfflineRouter.swift
//  MapTilerSDK
//

import Foundation

// Handles routing of offline asset requests to local file system paths.
//
// Only the files a map needs are served: the style, sprites, glyphs and tiles of a pack. Pack internals such as
// the manifest and metadata are never served, and paths that could leave the pack directory are rejected.
internal struct MTOfflineRouter {
    private let rootDirectory: URL

    // Tile extensions tried when the requested one is not on disk. Packs downloaded before the tile format
    // was detected from TileJSON store raster tiles as `.pbf`.
    private static let tileExtensions = ["pbf", "jpg", "png", "webp"]

    init(rootDirectory: URL = MTOfflineStoragePaths.rootDirectory) {
        self.rootDirectory = rootDirectory
    }

    // Resolves a virtual path to a local file URL and its MIME type.
    func resolve(path: String) -> (url: URL, mimeType: String)? {
        // Expected: offline/<packID>/<resource...>
        guard let components = Self.pathComponents(of: path),
            components.count >= 3,
            components[0] == "offline" else {
            return nil
        }

        let packDir = rootDirectory.appendingPathComponent(components[1], isDirectory: true)
        let resource = Array(components.dropFirst(2))

        let resolved: (url: URL, mimeType: String)?
        switch resource.first {
        case "style.json" where resource.count == 1:
            resolved = existingFile(packDir.appendingPathComponent("style.json"), mimeType: "application/json")
        case "glyphs":
            resolved = resolveGlyphs(packDir: packDir, components: Array(resource.dropFirst()))
        case "tiles":
            resolved = resolveTiles(packDir: packDir, components: Array(resource.dropFirst()))
        case let name? where resource.count == 1 && Self.isSpriteFile(name):
            let mimeType = name.hasSuffix(".json") ? "application/json" : "image/png"
            resolved = existingFile(packDir.appendingPathComponent(name), mimeType: mimeType)
        default:
            resolved = nil
        }

        guard let resolved, isInside(resolved.url, directory: packDir) else {
            return nil
        }
        return resolved
    }

    // Whether the path requests a glyph range of a pack. Ranges that were not downloaded are answered with an
    // empty glyph set, so the map renders the characters it has instead of failing the request.
    func isGlyphRequest(path: String) -> Bool {
        // offline, <packID>, glyphs, <fontstack>, <range>.pbf
        guard let components = Self.pathComponents(of: path), components.count == 5 else {
            return false
        }
        return components[0] == "offline" && components[2] == "glyphs" && Self.isGlyphRange(components[4])
    }

    // Splits the URL path into percent-decoded components. Returns nil for paths with empty, `.` or `..`
    // components, or components that decode to a path separator.
    static func pathComponents(of path: String) -> [String]? {
        let pathOnly = path.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false).first ?? ""
        guard pathOnly.hasPrefix("/") else {
            return nil
        }

        var components: [String] = []
        for rawComponent in pathOnly.dropFirst().split(separator: "/", omittingEmptySubsequences: false) {
            guard let component = String(rawComponent).removingPercentEncoding,
                !component.isEmpty,
                component != ".",
                component != "..",
                !component.contains("/"),
                !component.contains("\\"),
                !component.contains("\0") else {
                return nil
            }
            components.append(component)
        }
        return components
    }

    private static func isSpriteFile(_ name: String) -> Bool {
        name.hasPrefix("sprite") && (name.hasSuffix(".json") || name.hasSuffix(".png"))
    }

    // A glyph range file name such as `0-255.pbf`.
    private static func isGlyphRange(_ name: String) -> Bool {
        guard name.hasSuffix(".pbf") else { return false }
        let bounds = name.dropLast(".pbf".count).split(separator: "-", omittingEmptySubsequences: false)
        return bounds.count == 2 && bounds.allSatisfy { Int($0) != nil }
    }

    private func resolveGlyphs(packDir: URL, components: [String]) -> (url: URL, mimeType: String)? {
        // components: <fontstack>, <range>.pbf
        guard components.count == 2, Self.isGlyphRange(components[1]) else { return nil }

        let fontstack = components[0]
        let rangePbf = components[1]

        // Packs store glyphs under the whole font stack; fall back to the individual fonts of the stack.
        let fonts = [fontstack] + fontstack.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        let glyphsDir = packDir.appendingPathComponent("glyphs", isDirectory: true)

        for font in fonts where !font.isEmpty && font != "." && font != ".." {
            let fileURL = glyphsDir.appendingPathComponent(font, isDirectory: true).appendingPathComponent(rangePbf)
            if let resolved = existingFile(fileURL, mimeType: "application/x-protobuf") {
                return resolved
            }
        }

        return nil
    }

    private func resolveTiles(packDir: URL, components: [String]) -> (url: URL, mimeType: String)? {
        // components: <sourceId>, <z>, <x>, <y>.<ext>
        guard components.count == 4,
            let z = Int(components[1]),
            let x = Int(components[2]) else {
            return nil
        }

        let yWithExt = components[3] as NSString
        guard let y = Int(yWithExt.deletingPathExtension) else { return nil }
        let requestedExtension = yWithExt.pathExtension.lowercased()

        let tileDir = packDir.appendingPathComponent("tiles", isDirectory: true)
            .appendingPathComponent(components[0], isDirectory: true)
            .appendingPathComponent("\(z)", isDirectory: true)
            .appendingPathComponent("\(x)", isDirectory: true)

        let candidates = [requestedExtension] + Self.tileExtensions.filter { $0 != requestedExtension }
        for ext in candidates {
            let fileURL = tileDir.appendingPathComponent("\(y).\(ext)")
            if FileManager.default.fileExists(atPath: fileURL.path) {
                return (fileURL, tileMimeType(of: fileURL, extensionName: ext))
            }
        }
        return nil
    }

    private func existingFile(_ url: URL, mimeType: String) -> (url: URL, mimeType: String)? {
        FileManager.default.fileExists(atPath: url.path) ? (url, mimeType) : nil
    }

    private func isInside(_ url: URL, directory: URL) -> Bool {
        let directoryPath = directory.standardizedFileURL.resolvingSymlinksInPath().path
        let filePath = url.standardizedFileURL.resolvingSymlinksInPath().path
        return filePath.hasPrefix(directoryPath + "/")
    }

    // The MIME type of a tile, detected from its first bytes so that tiles stored with a wrong extension
    // are still decoded by the map.
    private func tileMimeType(of fileURL: URL, extensionName: String) -> String {
        if let handle = try? FileHandle(forReadingFrom: fileURL) {
            defer { try? handle.close() }
            let header = [UInt8](handle.readData(ofLength: 12))
            if header.starts(with: [0xFF, 0xD8, 0xFF]) {
                return "image/jpeg"
            }
            if header.starts(with: [0x89, 0x50, 0x4E, 0x47]) {
                return "image/png"
            }
            if header.count >= 12,
                header.starts(with: Array("RIFF".utf8)),
                Array(header[8..<12]) == Array("WEBP".utf8) {
                return "image/webp"
            }
        }
        return mimeType(for: extensionName)
    }

    private func mimeType(for extensionName: String) -> String {
        switch extensionName {
        case "json": return "application/json"
        case "png": return "image/png"
        case "pbf": return "application/x-protobuf"
        case "webp": return "image/webp"
        case "jpg", "jpeg": return "image/jpeg"
        default: return "application/octet-stream"
        }
    }
}
