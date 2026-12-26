//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTMapViewLifetimeTests.swift
//  MapTilerSDKTests
//

import Foundation
import Testing
@testable import MapTilerSDK

// Objects handed out by the map view can be kept alive by app code after the map view is gone.
// Calls on them must fail instead of crashing.
@Suite("Map View Lifetime Tests")
struct MTMapViewLifetimeTests {

    @MainActor
    @Test("style calls fail with bridgeNotLoaded once the map view is gone")
    func styleOutlivesMapView() async throws {
        let style = try await makeOrphaned { mapView in
            MTStyle(for: mapView, with: .streets, and: nil, applyStyle: false)
        }

        #expect(style.mapView == nil)

        let callbackResult = await withCheckedContinuation { continuation in
            style.moveLayer(id: "layer") { result in
                continuation.resume(returning: result)
            }
        }
        #expect(isBridgeNotLoaded(callbackResult))

        // Async wrappers built on the callback API must not hang.
        #expect(await style.getDescriptionForCurrentReferenceStyle() == "")

        await #expect(throws: MTError.self) {
            _ = try await style.getStyleLayers()
        }
    }

    @MainActor
    @Test("gesture service calls fail instead of crashing once the map view is gone")
    func gestureServiceOutlivesMapView() async throws {
        let service = try await makeOrphaned { mapView in
            try #require(mapView.gestureService)
        }

        let callbackResult = await withCheckedContinuation { continuation in
            service.isDragPanEnabled { result in
                continuation.resume(returning: result)
            }
        }
        #expect(isBridgeNotLoaded(callbackResult))
        #expect(await service.isDragPanEnabled() == false)

        await service.disableGesture(with: .dragPan)
        await service.enableDragPanGesture()
        #expect(service.enabledGestures[.dragPan] != nil)
    }

    @Test("event and style values can be sent across isolation domains")
    func publicValueTypesAreSendable() {
        requireSendable(MTEvent.self)
        requireSendable(MTData.self)
        requireSendable(MTSourceData.self)
        requireSendable(MTGestureType.self)
        requireSendable(MTExpression.self)
        requireSendable(MTFilter.self)
        requireSendable(MTLayerVisibility.self)
        requireSendable(MTLog.self)
        requireSendable(MTPackStats.self)
        requireSendable(MTOfflineTile.self)
    }

    // Creates an object from a map view, then releases the map view and waits until it is gone.
    @MainActor
    private func makeOrphaned<T>(_ make: (MTMapView) throws -> T) async throws -> T {
        weak var weakMapView: MTMapView?
        var object: T?

        try autoreleasepool {
            let mapView = MTMapView(frame: .zero)
            weakMapView = mapView
            object = try make(mapView)
        }

        for _ in 0..<50 where weakMapView != nil {
            try await Task.sleep(nanoseconds: 20_000_000)
        }

        try #require(weakMapView == nil)

        return try #require(object)
    }

    private func isBridgeNotLoaded<T>(_ result: Result<T, MTError>) -> Bool {
        if case .failure(.bridgeNotLoaded) = result {
            return true
        }

        return false
    }

    private func requireSendable<T: Sendable>(_ type: T.Type) {}
}
