//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTVideoSourceCommandsTests.swift
//  MapTilerSDK
//

import Testing
@testable import MapTilerSDK
import Foundation
import CoreLocation

@Suite(.serialized)
struct MTVideoSourceCommandsTests {
    @Test
    func testSeekVideoSourceToJS() {
        let coordinates: [CLLocationCoordinate2D] = [
            CLLocationCoordinate2D(latitude: 0, longitude: 0),
            CLLocationCoordinate2D(latitude: 0, longitude: 1),
            CLLocationCoordinate2D(latitude: 1, longitude: 1),
            CLLocationCoordinate2D(latitude: 1, longitude: 0)
        ]

        let source = MTVideoSource(
            identifier: "test-video-source",
            urls: [URL(string: "https://example.com/video.mp4")!],
            coordinates: coordinates
        )

        let command = SeekVideoSource(source: source, seconds: 12.5)
        let js = command.toJS()

        #expect(js.contains("const src = \(MTBridge.mapObject).getSource(\"test-video-source\");"))
        #expect(js.contains("if (src && typeof src.seek === 'function') {"))
        #expect(js.contains("src.seek(12.5);"))
    }
}
