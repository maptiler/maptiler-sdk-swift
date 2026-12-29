//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Foundation
import Testing
@testable import MapTilerSDK

@Suite("Offline router security")
struct MTOfflineRouterSecurityTests {

    // Creates a pack with the files a pack has on disk, including ones that must never be served.
    private func withPack(_ body: (MTOfflineRouter) throws -> Void) throws {
        let fileManager = FileManager.default
        let rootDir = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? fileManager.removeItem(at: rootDir) }

        let packDir = rootDir.appendingPathComponent("p")
        try fileManager.createDirectory(at: packDir.appendingPathComponent("tiles/v/1/2"), withIntermediateDirectories: true)
        try fileManager.createDirectory(at: packDir.appendingPathComponent("glyphs/Font"), withIntermediateDirectories: true)
        try Data([1]).write(to: packDir.appendingPathComponent("tiles/v/1/2/3.pbf"))
        try Data([1]).write(to: packDir.appendingPathComponent("glyphs/Font/0-255.pbf"))
        try Data("{}".utf8).write(to: packDir.appendingPathComponent("style.json"))
        try Data("{\"key\":\"secret\"}".utf8).write(to: packDir.appendingPathComponent("manifest.json"))
        try Data("{}".utf8).write(to: packDir.appendingPathComponent("metadata.json"))
        try Data("{}".utf8).write(to: rootDir.appendingPathComponent("background_tasks.json"))

        try body(MTOfflineRouter(rootDirectory: rootDir))
    }

    @Test func servesMapResources() throws {
        try withPack { router in
            #expect(router.resolve(path: "/offline/p/style.json") != nil)
            #expect(router.resolve(path: "/offline/p/tiles/v/1/2/3.pbf") != nil)
            #expect(router.resolve(path: "/offline/p/glyphs/Font/0-255.pbf") != nil)
            #expect(router.resolve(path: "/offline/p/glyphs/Font%2COther/0-255.pbf") != nil)
        }
    }

    @Test func doesNotServePackInternals() throws {
        try withPack { router in
            #expect(router.resolve(path: "/offline/p/manifest.json") == nil)
            #expect(router.resolve(path: "/offline/p/metadata.json") == nil)
        }
    }

    @Test func rejectsPathTraversal() throws {
        try withPack { router in
            let paths = [
                "/offline/p/tiles/../../p/manifest.json",
                "/offline/p/tiles/%2E%2E/%2E%2E/p/manifest.json",
                "/offline/p/tiles/v/..%2F..%2F..%2Fmanifest.json/2/3.pbf",
                "/offline/p/tiles/%2E%2E/%2E%2E/%2E%2E/background_tasks.json",
                "/offline/../p/style.json",
                "/offline/p/sprite..%2Fmanifest.json",
                "/offline/p/glyphs/%2E%2E/0-255.pbf",
                "/offline/p//style.json"
            ]
            for path in paths {
                #expect(router.resolve(path: path) == nil, "\(path) must not resolve")
            }
            #expect(!router.isGlyphRequest(path: "/offline/p/glyphs/../manifest.json"))
        }
    }

    @Test func rejectsMalformedTileCoordinates() throws {
        try withPack { router in
            #expect(router.resolve(path: "/offline/p/tiles/v/a/2/3.pbf") == nil)
            #expect(router.resolve(path: "/offline/p/tiles/v/1/2/three.pbf") == nil)
        }
    }

    @Test func ignoresQueryString() throws {
        try withPack { router in
            #expect(router.resolve(path: "/offline/p/style.json?v=1") != nil)
        }
    }
}
