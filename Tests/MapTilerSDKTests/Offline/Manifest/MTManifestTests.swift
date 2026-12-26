//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Foundation
import Testing
@testable import MapTilerSDK

@Suite("MTManifest Tests")
struct MTManifestTests {
    @Test("Decoding keeps the stored format version")
    func testDecodingKeepsStoredVersion() throws {
        let manifest = MTManifest(
            metadata: MTManifestMetadata(
                referenceStyle: .base,
                bbox: MTBoundingBox(minLon: 0, minLat: 0, maxLon: 1, maxLat: 1),
                minZoom: 0,
                maxZoom: 0,
                pixelRatio: 1.0
            )
        )
        var json = try #require(
            try JSONSerialization.jsonObject(with: JSONEncoder().encode(manifest)) as? [String: Any]
        )
        #expect(json["version"] as? String == "1")

        json["version"] = "2"
        let decoded = try JSONDecoder().decode(MTManifest.self, from: JSONSerialization.data(withJSONObject: json))

        #expect(decoded.version == "2")
    }
}
