//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTGestureServiceTests.swift
//  MapTilerSDKTests
//

import Foundation
import Testing
@testable import MapTilerSDK

@Suite("Gesture Service Tests")
struct MTGestureServiceTests {

    @MainActor
    @Test("disable followed immediately by enable leaves the gesture enabled")
    func disableThenEnableLeavesGestureEnabled() async throws {
        let (mapView, executor) = makeMapView()
        let service = try #require(mapView.gestureService)

        await withCheckedContinuation { continuation in
            service.disableGesture(with: .dragPan)
            service.enableDragPanGesture { _ in continuation.resume() }
        }
        await settle()

        #expect(service.enabledGestures[.dragPan] != nil)
        #expect(mapView.options?.dragPanIsEnabled == true)
        #expect(executor.commands.filter { $0.hasPrefix("DragPan") } == ["DragPanDisable", "DragPanEnable"])
    }

    @MainActor
    @Test("enable followed immediately by disable leaves the gesture disabled")
    func enableThenDisableLeavesGestureDisabled() async throws {
        let (mapView, executor) = makeMapView()
        let service = try #require(mapView.gestureService)

        await withCheckedContinuation { continuation in
            service.enableTwoFingerDragPitchGesture()
            service.disableGesture(with: .twoFingersDragPitch) { _ in continuation.resume() }
        }
        await settle()

        #expect(service.enabledGestures[.twoFingersDragPitch] == nil)
        #expect(mapView.options?.shouldDragToPitch == false)
        #expect(
            executor.commands.filter { $0.hasPrefix("TwoFingersDragPitch") }
                == ["TwoFingersDragPitchEnable", "TwoFingersDragPitchDisable"]
        )
    }

    @MainActor
    @Test("disabling a gesture that is already disabled still calls the completion handler")
    func disablingDisabledGestureCompletes() async throws {
        let (mapView, _) = makeMapView()
        let service = try #require(mapView.gestureService)
        var completions = 0

        service.disableGesture(with: .doubleTapZoomIn) { _ in completions += 1 }
        await settle()
        #expect(service.enabledGestures[.doubleTapZoomIn] == nil)

        service.disableGesture(with: .doubleTapZoomIn) { _ in completions += 1 }
        await settle()

        #expect(completions == 2)
    }

    @MainActor
    @Test("async enable updates the map options")
    func asyncEnableUpdatesOptions() async throws {
        let (mapView, _) = makeMapView()
        let service = try #require(mapView.gestureService)

        await service.disableGesture(with: .pinchRotateAndZoom)
        #expect(mapView.options?.shouldPinchToRotateAndZoom == false)

        await service.enablePinchRotateAndZoomGesture()
        #expect(mapView.options?.shouldPinchToRotateAndZoom == true)
        #expect(service.enabledGestures[.pinchRotateAndZoom] != nil)
    }

    @MainActor
    private func makeMapView() -> (MTMapView, CommandRecordingExecutor) {
        let executor = CommandRecordingExecutor()
        let mapView = MTMapView(frame: .zero)
        mapView.bridge?.executor = executor

        return (mapView, executor)
    }

    // Lets Tasks started by the callback API run to completion.
    @MainActor
    private func settle() async {
        for _ in 0..<20 {
            await Task.yield()
        }
        try? await Task.sleep(nanoseconds: 50_000_000)
    }
}

@MainActor
private final class CommandRecordingExecutor: MTCommandExecutable {
    private(set) var commands: [String] = []

    func execute(_ command: MTCommand) async throws -> MTBridgeReturnType {
        // The map's own startup commands can arrive here too once its page has loaded.
        commands.append(String(describing: type(of: command)))

        // The web view answers asynchronously.
        await Task.yield()

        return .null
    }
}
