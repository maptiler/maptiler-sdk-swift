//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTGestureService.swift
//  MapTilerSDK
//

/// Service responsible for gesture handling and state.
@MainActor
public class MTGestureService {
    /// List of the enabled gestures on the map.
    public private(set) var enabledGestures: [MTGestureType: MTGesture] = [:]

    private var bridge: MTBridge!
    private var eventProcessor: EventProcessor!
    private weak var mapView: MTMapView?

    private init() {}

    package init(bridge: MTBridge, eventProcessor: EventProcessor, mapView: MTMapView) {
        self.bridge = bridge
        self.eventProcessor = eventProcessor
        self.mapView = mapView

        enabledGestures[.doubleTapZoomIn] = MTGestureFactory.makeGesture(with: .doubleTapZoomIn, bridge: bridge)
        enabledGestures[.dragPan] = MTGestureFactory.makeGesture(with: .dragPan, bridge: bridge)
        enabledGestures[.twoFingersDragPitch] = MTGestureFactory.makeGesture(with: .twoFingersDragPitch, bridge: bridge)
        enabledGestures[.pinchRotateAndZoom] = MTGestureFactory.makeGesture(with: .pinchRotateAndZoom, bridge: bridge)
    }

    /// Removes the gesture with the provided type from the map.
    /// - Parameters:
    ///   - type: type of gesture to disable.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func disableGesture(with type: MTGestureType, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        let gesture = unregisterGesture(type)

        Task {
            await gesture.disable()
            completionHandler?(.success(()))
        }
    }

    /// Enables drag to pan gesture.
    /// - Parameters:
    ///   - options: Drag to pan options (optional).
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func enableDragPanGesture(
        options: MTDragPanOptions? = nil,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        let gesture = registerGesture(.dragPan)

        Task {
            await Self.enableDragPan(gesture, options: options)
            completionHandler?(.success(()))
        }
    }

    /// Checks if drag to pan gesture is enabled.
    /// - Parameter completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func isDragPanEnabled(completionHandler: @escaping (Result<Bool, MTError>) -> Void) {
        guard let mapView else {
            completionHandler(.failure(MTError.bridgeNotLoaded))
            return
        }

        mapView.runCommandWithBoolReturnValue(DragPanIsEnabled(), completion: completionHandler)
    }

    /// Checks if drag to pan gesture is active.
    /// - Parameter completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func isDragPanActive(completionHandler: @escaping (Result<Bool, MTError>) -> Void) {
        guard let mapView else {
            completionHandler(.failure(MTError.bridgeNotLoaded))
            return
        }

        mapView.runCommandWithBoolReturnValue(DragPanIsActive(), completion: completionHandler)
    }

    /// Checks if pinch to rotate and zoom gesture is enabled.
    /// - Parameter completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func isPinchRotateAndZoomEnabled(completionHandler: @escaping (Result<Bool, MTError>) -> Void) {
        guard let mapView else {
            completionHandler(.failure(MTError.bridgeNotLoaded))
            return
        }

        mapView.runCommandWithBoolReturnValue(PinchRotateAndZoomIsEnabled(), completion: completionHandler)
    }

    /// Checks if pinch to rotate and zoom gesture is active.
    /// - Parameter completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func isPinchRotateAndZoomActive(completionHandler: @escaping (Result<Bool, MTError>) -> Void) {
        guard let mapView else {
            completionHandler(.failure(MTError.bridgeNotLoaded))
            return
        }

        mapView.runCommandWithBoolReturnValue(PinchRotateAndZoomIsActive(), completion: completionHandler)
    }

    /// Enables pinch to rotate and zoom gesture.
    /// - Parameters:
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func enablePinchRotateAndZoomGesture(completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        enableGesture(.pinchRotateAndZoom, completionHandler: completionHandler)
    }

    /// Enables two fingers drag pitch gesture.
    ///  - Parameters:
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func enableTwoFingerDragPitchGesture(completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        enableGesture(.twoFingersDragPitch, completionHandler: completionHandler)
    }

    /// Enables double tap zoom in gesture.
    /// - Parameters:
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func enableDoubleTapZoomInGesture(completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        enableGesture(.doubleTapZoomIn, completionHandler: completionHandler)
    }

    /// Sets the double tap sensitivity level (i.e. required time between taps).
    /// - Parameters:
    ///   - completionHandler: A handler block to execute when function finishes.
    /// - Note: Default: 0.4
    public func setDoubleTapSensitivity(_ sensitivity: Double) {
        eventProcessor.setDoubleTapSensitivity(sensitivity)
    }
}

// Concurrency
extension MTGestureService {
    /// Removes the gesture with the provided type from the map.
    /// - Parameters:
    ///   - type: type of gesture to disable.
    public func disableGesture(with type: MTGestureType) async {
        await unregisterGesture(type).disable()
    }

    /// Enables drag to pan gesture.
    /// - Parameters:
    ///   - options: Drag to pan options (optional).
    public func enableDragPanGesture(options: MTDragPanOptions? = nil) async {
        await Self.enableDragPan(registerGesture(.dragPan), options: options)
    }

    /// Checks if drag to pan gesture is enabled.
    public func isDragPanEnabled() async -> Bool {
        await withCheckedContinuation { continuation in
            isDragPanEnabled { result in
                switch result {
                case .success(let isEnabled):
                    continuation.resume(returning: isEnabled)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    /// Checks if drag to pan gesture is active.
    public func isDragPanActive() async -> Bool {
        await withCheckedContinuation { continuation in
            isDragPanActive { result in
                switch result {
                case .success(let isActive):
                    continuation.resume(returning: isActive)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    /// Checks if pinch to rotate and zoom gesture is enabled.
    public func isPinchRotateAndZoomEnabled() async -> Bool {
        await withCheckedContinuation { continuation in
            isPinchRotateAndZoomEnabled { result in
                switch result {
                case .success(let isEnabled):
                    continuation.resume(returning: isEnabled)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    /// Checks if pinch to rotate and zoom gesture is active.
    public func isPinchRotateAndZoomActive() async -> Bool {
        await withCheckedContinuation { continuation in
            isPinchRotateAndZoomActive { result in
                switch result {
                case .success(let isActive):
                    continuation.resume(returning: isActive)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    /// Enables pinch to rotate and zoom gesture.
    public func enablePinchRotateAndZoomGesture() async {
        await registerGesture(.pinchRotateAndZoom).enable()
    }

    /// Enables two fingers drag pitch gesture.
    public func enableTwoFingerDragPitchGesture() async {
        await registerGesture(.twoFingersDragPitch).enable()
    }

    /// Enables double tap zoom in gesture.
    public func enableDoubleTapZoomInGesture() async {
        await registerGesture(.doubleTapZoomIn).enable()
    }
}

// State is updated synchronously, before the bridge call is made, so overlapping calls
// cannot leave it out of sync with the map: the last call wins, and the bridge delivers
// the commands to the map in the same order.
extension MTGestureService {
    private func registerGesture(_ type: MTGestureType) -> MTGesture {
        let gesture = MTGestureFactory.makeGesture(with: type, bridge: bridge)
        enabledGestures[type] = gesture
        setOption(for: type, isEnabled: true)

        return gesture
    }

    // Disabling is idempotent on the map, so the command is sent even when the gesture
    // is not tracked as enabled.
    private func unregisterGesture(_ type: MTGestureType) -> MTGesture {
        let gesture = enabledGestures.removeValue(forKey: type)
            ?? MTGestureFactory.makeGesture(with: type, bridge: bridge)
        setOption(for: type, isEnabled: false)

        return gesture
    }

    private func enableGesture(_ type: MTGestureType, completionHandler: ((Result<Void, MTError>) -> Void)?) {
        let gesture = registerGesture(type)

        Task {
            await gesture.enable()
            completionHandler?(.success(()))
        }
    }

    private static func enableDragPan(_ gesture: MTGesture, options: MTDragPanOptions?) async {
        if let options, let dragPanGesture = gesture as? MTDragPanGesture {
            await dragPanGesture.enable(with: options)
        } else {
            await gesture.enable()
        }
    }

    private func setOption(for type: MTGestureType, isEnabled: Bool) {
        switch type {
        case .doubleTapZoomIn:
            mapView?.options?.setDoubleTapShouldZoom(isEnabled)
        case .dragPan:
            mapView?.options?.setDragPanIsEnabled(isEnabled)
        case .twoFingersDragPitch:
            mapView?.options?.setShouldDragToPitch(isEnabled)
        case .pinchRotateAndZoom:
            mapView?.options?.setShouldPinchToRotateAndZoom(isEnabled)
        }
    }
}
