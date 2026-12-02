//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTRemoveMapTests.swift
//  MapTilerSDKTests
//

import Testing
@testable import MapTilerSDK

@Suite("Remove Map Command Tests")
struct MTRemoveMapTests {

    @Test("toJS generates the correct javascript command")
    func testToJS() async throws {
        let command = RemoveMap()
        #expect(command.toJS() == "map.remove();")
    }

    // Regression: destroy() is called from deinit and used to spawn a Task capturing self,
    // which crashed once the map view was deallocated.
    @MainActor
    @Test("destroy is idempotent and safe across deallocation")
    func destroyIsSafeAcrossDeallocation() async throws {
        weak var weakMapView: MTMapView?

        do {
            let mapView = MTMapView(frame: .zero)
            weakMapView = mapView

            mapView.destroy()
            mapView.destroy()

            #expect(mapView.bridge == nil)
            #expect(mapView.eventProcessor == nil)
        }

        // Let any work scheduled during teardown run against the released instance.
        await Task.yield()
        try await Task.sleep(nanoseconds: 100_000_000)

        #expect(weakMapView == nil)
    }

}
