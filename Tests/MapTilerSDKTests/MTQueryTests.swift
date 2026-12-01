//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Testing
@testable import MapTilerSDK
import Foundation
import CoreLocation

@Suite
struct MTQueryTests {
    @Test func queryRenderedFeaturesCommand_matchesExpectedJS() async throws {
        let point = CGPoint(x: 100, y: 200)
        let command = QueryRenderedFeatures(point: point, layers: ["layer1"], filter: "[\"==\", \"id\", 1]")
        let jsString = command.toJS()

        #expect(jsString.contains("map.queryRenderedFeatures([100.000000, 200.000000]"))
        #expect(jsString.contains("\"layers\":[\"layer1\"]"))
        #expect(jsString.contains("\"filter\":\"[\\\"==\\\", \\\"id\\\", 1]\""))
        #expect(jsString.contains("JSON.stringify"))
    }

    @Test func queryRenderedFeaturesInRectCommand_matchesExpectedJS() async throws {
        let rect = CGRect(x: 10, y: 20, width: 30, height: 40)
        // Rect gives [[minX, minY], [maxX, maxY]] which is [[10, 20], [40, 60]]
        let command = QueryRenderedFeaturesInRect(rect: rect, layers: ["layer2"], filter: "[\"==\", \"id\", 2]")
        let jsString = command.toJS()

        #expect(jsString.contains("map.queryRenderedFeatures([[10.000000, 20.000000], [40.000000, 60.000000]]"))
        #expect(jsString.contains("\"layers\":[\"layer2\"]"))
        #expect(jsString.contains("\"filter\":\"[\\\"==\\\", \\\"id\\\", 2]\""))
        #expect(jsString.contains("JSON.stringify"))
    }

    @Test func querySourceFeaturesCommand_matchesExpectedJS() async throws {
        let command = QuerySourceFeatures(sourceId: "my-source", sourceLayer: "my-layer", filter: "[\"==\", \"id\", 3]")
        let jsString = command.toJS()

        #expect(jsString.contains("map.querySourceFeatures(\"my-source\""))
        #expect(jsString.contains("\"sourceLayer\":\"my-layer\""))
        #expect(jsString.contains("\"filter\":\"[\\\"==\\\", \\\"id\\\", 3]\""))
        #expect(jsString.contains("JSON.stringify"))
    }

    @Test func queryTerrainElevationCommand_matchesExpectedJS() async throws {
        let coordinates = CLLocationCoordinate2D(latitude: 50.08, longitude: 14.42)
        let command = QueryTerrainElevation(coordinates: coordinates)
        let jsString = command.toJS()

        #expect(jsString.contains("map.queryTerrainElevation([14.420000, 50.080000])"))
    }
}
