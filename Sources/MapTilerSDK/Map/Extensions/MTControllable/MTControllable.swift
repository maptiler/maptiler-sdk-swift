//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTControllable.swift
//  MapTilerSDK
//

import Foundation

/// Defines methods for adding the map controls.
@MainActor
public protocol MTControllable {
    /// Adds the MapTiler logo control to the map.
    ///  - Parameters:
    ///     - position: Map position to add the control to.
    func addMapTilerLogoControl(id: String, position: MTMapCorner) async

    /// Adds the logo control to the map.
    ///  - Parameters:
    ///     - logoURL: URL of the logo image resource.
    ///     - linkURL: URL of the anchor link.
    ///     - position: Map position to add the control to.
    func addLogoControl(id: String, name: String, logoURL: URL, linkURL: URL, position: MTMapCorner) async

    /// Adds the navigation control to the map.
    ///  - Parameters:
    ///     - position: Map position to add the control to.
    ///     - showCompass: If true the compass button is included.
    ///     - showZoom: If true the zoom-in and zoom-out buttons are included.
    ///     - visualizePitch: If true the pitch is visualized by rotating X-axis of compass.
    func addNavigationControl(
        id: String,
        position: MTMapCorner,
        showCompass: Bool,
        showZoom: Bool,
        visualizePitch: Bool
    ) async

    /// Toggles the compass visibility on the navigation control.
    /// - Parameters:
    ///   - showCompass: If true the compass button is included.
    func navigationControlShowCompass(_ showCompass: Bool) async

    /// Toggles the zoom controls visibility on the navigation control.
    /// - Parameters:
    ///   - showZoom: If true the zoom-in and zoom-out buttons are included.
    func navigationControlShowZoom(_ showZoom: Bool) async

    /// Toggles the pitch visualization on the navigation control compass.
    /// - Parameters:
    ///   - visualizePitch: If true the pitch is visualized by rotating X-axis of compass.
    func navigationControlVisualizePitch(_ visualizePitch: Bool) async

    /// Adds the terrain control to the map.
    /// - Parameters:
    ///   - position: Map position to add the control to.
    func addTerrainControl(id: String, position: MTMapCorner) async

    /// Adds the attribution control to the map.
    /// - Parameters:
    ///   - position: Map position to add the control to.
    ///   - compact: If true, force a compact attribution that shows on click. If false, force the full attribution
    ///              control. The default is a responsive attribution that collapses when the map is less than 640
    ///              pixels wide.
    ///   - customAttribution: String or strings to show in addition to any other attributions.
    func addAttributionControl(id: String, position: MTMapCorner, compact: Bool?, customAttribution: [String]?) async

    /// Adds the attribution control to the map.
    /// - Parameters:
    ///   - position: Map position to add the control to.
    ///   - compact: If true, force a compact attribution that shows on click. If false, force the full attribution
    ///              control. The default is a responsive attribution that collapses when the map is less than 640
    ///              pixels wide.
    ///   - customAttribution: String to show in addition to any other attributions.
    func addAttributionControl(id: String, position: MTMapCorner, compact: Bool?, customAttribution: String?) async

    /// Adds the scale control to the map.
    /// - Parameters:
    ///   - position: Map position to add the control to.
    ///   - maxWidth: The maximum length of the scale control in pixels.
    ///   - unit: Unit of the distance.
    func addScaleControl(id: String, position: MTMapCorner, maxWidth: Int?, unit: MTUnit?) async

    /// Changes the unit of the scale control.
    /// - Parameters:
    ///   - unit: Unit of the distance.
    func setScaleControlUnit(_ unit: MTUnit) async

    /// Checks if a control is added to the map.
    /// - Parameters:
    ///   - id: The id of the control.
    /// - Returns: True if the control is present.
    func hasControl(id: String) async -> Result<Bool, MTError>

    /// Removes a control from the map.
    /// - Parameters:
    ///   - id: The id of the control.
    func removeControl(id: String) async
}
