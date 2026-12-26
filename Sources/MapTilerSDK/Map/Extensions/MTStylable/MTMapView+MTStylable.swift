//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTMapView+MTStylable.swift
//  MapTilerSDK
//

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif
import CoreLocation

// swiftlint:disable file_length

extension MTMapView: MTStylable {
    /// Sets the value of the style's glyphs property.
    /// - Parameters:
    ///   - url: URL of the Glyph
    ///   - options: Supporting type to add validation to another style related type.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setGlyphs(
        url: URL,
        options: MTStyleSetterOptions?,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(
            SetGlyphs(url: url, options: options),
            completion: completionHandler
        )
    }

    /// Sets the map labels language.
    ///
    /// The language generally depends on the style. Whenever a label is not supported in the defined language,
    /// it falls back to MTLanguage.latin.
    /// - Parameters:
    ///   - language: The language to be applied.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setLanguage(_ language: MTLanguage, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(SetLanguage(language: language), completion: completionHandler)
        options?.setLanguage(language)
    }

    /// Sets the map labels secondary language.
    ///
    /// - Parameters:
    ///   - language: The language to be applied.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setSecondaryLanguage(
        _ language: MTLanguage,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetSecondaryLanguage(language: language), completion: completionHandler)
        options?.setSecondaryLanguage(language)
    }

    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setSprite(_ url: URL, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(SetSprite(url: url), completion: completionHandler)
    }

    /// Sets the any combination of light values.
    /// - Parameters:
    ///   - light: Light properties to set.
    ///   - options: Supporting type to add validation to another style related type.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setLight(
        _ light: MTLight,
        options: MTStyleSetterOptions?,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetLight(light: light, options: options), completion: completionHandler)
    }

    /// Sets the sky configuration for the map.
    /// - Parameters:
    ///   - sky: Sky definition.
    ///   - options: Supporting type to add validation to another style related type.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setSky(
        _ sky: MTSky,
        options: MTStyleSetterOptions?,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetSky(sky: sky, options: options), completion: completionHandler)
    }

    /// Sets the space background for globe projection (cubemap/spacebox).
    /// - Parameters:
    ///   - space: Space configuration or a boolean to enable default.
    ///   - completionHandler: A handler block to execute when function finishes.
    /// - Note: Make sure space is enabled and projection is set to Globe before initializing the map via MTMapOptions.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setSpace(
        _ space: MTSpaceOption,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetSpace(space: space), completion: completionHandler)
        options?.setSpace(space)
    }

    /// Sets the atmospheric halo (glow) around the globe.
    /// - Parameters:
    ///   - halo: Halo configuration or a boolean to enable default.
    ///   - completionHandler: A handler block to execute when function finishes.
    /// - Note: Make sure halo is enabled and projection is set to Globe before initializing the map via MTMapOptions.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setHalo(
        _ halo: MTHaloOption,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetHalo(halo: halo), completion: completionHandler)
        options?.setHalo(halo)
    }

    /// Disables state transitions/animations for halo updates.
    /// - Parameters:
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func disableHaloAnimations(
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(DisableHaloAnimations(), completion: completionHandler)
    }

    /// Disables state transitions/animations for space updates.
    /// - Parameters:
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func disableSpaceAnimations(
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(DisableSpaceAnimations(), completion: completionHandler)
    }

    /// Sets the state of shouldRenderWorldCopies.
    ///
    /// If true , multiple copies of the world will be rendered side by side beyond -180 and 180 degrees longitude.
    /// If set to false:
    /// When the map is zoomed out far enough that a single representation of the world does not
    /// fill the map's entire container, there will be blank space beyond 180 and -180 degrees longitude.
    /// When the map is zoomed out far enough that a single representation of the world does not fill the
    /// map's entire container, there will be blank space beyond 180 and -180 degrees longitude.
    /// Features that cross 180 and -180 degrees longitude will be cut in two (with one portion on
    /// the right edge of the map and the other on the left edge of the map) at every zoom level.
    ///  - Parameters:
    ///     - shouldRenderWorldCopies: Boolean indicating whether world copies should be rendered.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setShouldRenderWorldCopies(
        _ shouldRenderWorldCopies: Bool,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(
            SetShouldRenderWorldCopies(shouldRenderWorldCopies: shouldRenderWorldCopies),
            completion: completionHandler
        )

        options?.setShouldRenderWorldCopies(shouldRenderWorldCopies)
    }

    /// Registers an image with the current style so it can be referenced by layers and annotations.
    /// - Parameters:
    ///   - name: Unique identifier for the image.
    ///   - image: Image to register.
    ///   - options: Additional configuration that controls how the image is rendered.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func addImage(
        name: String,
        image: UIImage,
        options: MTStyleImageOptions? = nil,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        guard let command = AddImage(name: name, image: image, options: options) else {
            completionHandler?(.failure(.unknown(description: "Failed to encode image for addImage command.")))
            return
        }

        runCommand(command, completion: completionHandler)
    }

    /// Removes a previously added image by name.
    /// Use to clean up icons no longer referenced by layers.
    /// - Parameters:
    ///   - name: Unique identifier for the image to remove.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func removeImage(
        name: String,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(RemoveImage(name: name), completion: completionHandler)
    }

    /// Checks whether an image exists.
    /// - Parameters:
    ///   - id: The ID of the image.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func hasImage(
        id: String,
        completionHandler: ((Result<Bool, MTError>) -> Void)? = nil
    ) {
        runCommandWithBoolReturnValue(HasImage(id: id), completion: completionHandler)
    }

    /// Lists all images in the style.
    /// - Parameters:
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func listImages(
        completionHandler: @escaping (Result<[String], MTError>) -> Void
    ) {
        runCommandWithStringReturnValue(ListImages()) { result in
            switch result {
            case .success(let jsonString):
                if jsonString == "null" {
                    completionHandler(.success([]))
                } else if let data = jsonString.data(using: .utf8),
                    let array = try? JSONDecoder().decode([String].self, from: data) {
                    completionHandler(.success(array))
                } else {
                    completionHandler(.failure(.unknown(description: "Failed to parse images list")))
                }
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Updates an image in a style.
    /// - Parameters:
    ///   - name: Unique identifier for the image to update.
    ///   - image: New image to set.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func updateImage(
        name: String,
        image: UIImage,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        guard let command = UpdateImage(name: name, image: image) else {
            completionHandler?(.failure(.unknown(description: "Failed to encode image for updateImage command.")))
            return
        }

        runCommand(command, completion: completionHandler)
    }

    /// Registers a sprite with the current style so it can be referenced by layers and annotations.
    /// - Parameters:
    ///   - id: Unique identifier for the sprite.
    ///   - url: URL pointing to the sprite resource.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func addSprite(
        id: String,
        url: URL,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(AddSprite(id: id, url: url), completion: completionHandler)
    }

    /// Removes a sprite from the current style.
    /// Use to detach a sprite and free related resources.
    /// - Parameters:
    ///   - id: Unique identifier for the sprite.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func removeSprite(
        id: String,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(RemoveSprite(id: id), completion: completionHandler)
    }

    /// Adds a marker to the map.
    /// - Parameters:
    ///    - marker: Marker to be added to the map.
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func addMarker(_ marker: MTMarker, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        style?.registerMarker(marker)
        runCommand(AddMarker(marker: marker), completion: completionHandler)
    }

    /// Adds multiple markers to the map.
    ///
    /// Batch adding is preferred way of adding multiple markers to the map.
    /// - Parameters:
    ///    - markers: Markers to be added to the map.
    ///    - withSingleIcon: Optional single image to use for all markers.
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func addMarkers(
        _ markers: [MTMarker],
        withSingleIcon: UIImage?,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        markers.forEach { style?.registerMarker($0) }
        runCommand(AddMarkers(markers: markers, withSingleIcon: withSingleIcon), completion: completionHandler)
    }

    /// Removes a marker from the map.
    /// - Parameters:
    ///    - marker: Marker to be removed from the map.
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func removeMarker(_ marker: MTMarker, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        style?.unregisterMarker(marker.identifier)
        runCommand(RemoveMarker(marker: marker), completion: completionHandler)
    }

    /// Removes multiple markers from the map.
    ///
    /// Batch removing is preferred way of removing multiple markers from the map.
    /// - Parameters:
    ///    - markers: Markers to be removed from the map.
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func removeMarkers(_ markers: [MTMarker], completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        markers.forEach { style?.unregisterMarker($0.identifier) }
        runCommand(RemoveMarkers(markers: markers), completion: completionHandler)
    }

    /// Adds a text popup to the map.
    /// - Parameters:
    ///    - popup: Popup to be added to the map.
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func addTextPopup(_ popup: MTTextPopup, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        // Register for popup events before adding to map
        addContentDelegate(popup)
        runCommand(AddTextPopup(popup: popup), completion: completionHandler)
    }

    /// Removes a text popup from the map.
    /// - Parameters:
    ///    - popup: Popup to be removed from the map.
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func removeTextPopup(_ popup: MTTextPopup, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(RemoveTextPopup(popup: popup), completion: completionHandler)
    }

    /// Returns the projection currently active on the map.
    /// - Parameters:
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getProjection(completionHandler: ((Result<MTProjectionType, MTError>) -> Void)? = nil) {
        runCommandWithProjectionReturnValue(GetProjection(), completion: completionHandler)
    }

    /// Enables the globe projection visualization.
    /// - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func enableGlobeProjection(completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(EnableGlobeProjection(), completion: completionHandler)

        options?.setProjection(.globe)

        // Do not implicitly create a space layer here; caller can setSpace explicitly
    }

    /// Enables the mercator projection visualization.
    /// - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func enableMercatorProjection(completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(EnableMercatorProjection(), completion: completionHandler)
        options?.setProjection(.mercator)
    }

    /// Returns true if the current projection is globe; otherwise false.
    /// - Parameters:
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func isGlobeProjection(
        completionHandler: ((Result<Bool, MTError>) -> Void)? = nil
    ) {
        runCommandWithBoolReturnValue(
            IsGlobeProjection(),
            completion: completionHandler
        )
    }

    /// Enables the 3D terrain visualization.
    /// - Parameters:
    ///    - exaggerationFactor: Factor for volume boosting.
    ///    - completionHandler: A handler block to execute when function finishes.
    /// - Note: Default is 1.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func enableTerrain(
        exaggerationFactor: Double = 1.0,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        let terrainId = "maptiler-terrain"

        // If we are offline, the JS SDK's enableTerrain() will try to fetch from api.maptiler.com, which fails.
        // Instead, we manually inject the local source if it's missing.
        var isOffline = false
        var packID: String?

        if let currentStyle = style?.referenceStyle,
            case .custom(let url) = currentStyle,
            url.path.contains("/offline/") {
            isOffline = true

            // Extract packID from the URL path: /offline/{packID}/style.json
            let pathComponents = url.pathComponents
            if let offlineIndex = pathComponents.firstIndex(of: "offline"), offlineIndex + 1 < pathComponents.count {
                packID = pathComponents[offlineIndex + 1]
            }
        }

        if isOffline, let pid = packID {
            let server = MTOfflineHTTPServer.shared
            let baseURL = server.baseURLString()
            let cleanBaseURL = baseURL.hasSuffix("/") ? String(baseURL.dropLast()) : baseURL

            let tilesDirectory = MTOfflineStoragePaths.packDirectory(for: pid).appendingPathComponent("tiles")
            let ext = MTStoredTileRange.storedExtension(tilesDirectory: tilesDirectory, sourceId: terrainId) ?? "webp"
            let tilesPath = "/offline/\(pid)/tiles/\(terrainId)/{z}/{x}/{y}.\(ext)"
            let localURL = URL(string: "\(cleanBaseURL)\(tilesPath)")!
            let terrainSource = MTRasterDEMSource(identifier: terrainId, tiles: [localURL])

            Task { [weak self] in
                guard let self = self else { return }
                if !(self.style?.sourceExists(withId: terrainId) ?? false) {
                    try? await self.style?.addSource(terrainSource)
                }

                self.runCommand(
                    SetTerrain(sourceId: terrainId, exaggeration: exaggerationFactor),
                    completion: completionHandler
                )
            }
        } else {
            runCommand(EnableTerrain(exaggerationFactor: exaggerationFactor), completion: completionHandler)
        }

        options?.setTerrainIsEnabled(true)
        options?.setTerrainExaggeration(exaggerationFactor)
    }

    /// Disables  the 3D terrain visualization.
    /// - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func disableTerrain(completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        var isOffline = false
        if let currentStyle = style?.referenceStyle,
            case .custom(let url) = currentStyle,
            url.path.contains("/offline/") {
            isOffline = true
        }

        if isOffline {
            runCommand(SetTerrain(sourceId: "maptiler-terrain", exaggeration: 0), completion: completionHandler)
        } else {
            runCommand(DisableTerrain(), completion: completionHandler)
        }

        options?.setTerrainIsEnabled(false)
    }

    /// Sets the terrain exaggeration.
    /// - Parameters:
    ///    - exaggeration: The new exaggeration factor.
    ///    - animate: Whether to animate the transition. Defaults to `true`.
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setTerrainExaggeration(
        _ exaggeration: Double,
        animate: Bool = true,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetTerrainExaggeration(exaggeration: exaggeration, animate: animate), completion: completionHandler)
        options?.setTerrainExaggeration(exaggeration)
    }

    /// Sets the animation duration of the terrain transitions.
    /// - Parameters:
    ///    - duration: The duration in milliseconds.
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setTerrainAnimationDuration(
        _ duration: Double,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetTerrainAnimationDuration(duration: duration), completion: completionHandler)
    }

    /// Sets the 3D terrain on the map.
    /// - Parameters:
    ///    - sourceId: The ID of the terrain source.
    ///    - exaggeration: Factor for volume boosting.
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setTerrain(
        sourceId: String,
        exaggeration: Double? = nil,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetTerrain(sourceId: sourceId, exaggeration: exaggeration), completion: completionHandler)
        options?.setTerrainIsEnabled(true)
        if let exaggeration = exaggeration {
            options?.setTerrainExaggeration(exaggeration)
        }
    }

    /// Removes the 3D terrain from the map.
    /// - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setTerrain(completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(SetTerrain(), completion: completionHandler)
        options?.setTerrainIsEnabled(false)
    }

    /// Returns boolean value indicating whether 3D terrain visualization is enabled.
    ///  - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func hasTerrain(
        completionHandler: ((Result<Bool, MTError>) -> Void)? = nil
    ) {
        runCommandWithBoolReturnValue(
            HasTerrain(),
            completion: completionHandler
        )
    }

    /// Sets the map's vertical field of view, in degrees.
    ///
    /// The internal camera has a default vertical field of view of a wide ~36.86 degrees. In globe mode,
    /// such a large FOV reduces the amount of the Earth that can be seen at once and exaggerates
    /// the central part, comparably to a fisheye lens. In many cases, a narrower FOV is preferable.
    ///  - Parameters:
    ///    - degrees: The vertical field of view to set, in degrees (0-180).
    ///    - completionHandler: A handler block to execute when function finishes.
    ///  - Note: Default is 36.87.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setVerticalFieldOfView(
        degrees: Double = 36.87,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(
            SetVerticalFieldOfView(
                degrees: degrees
            ),
            completion: completionHandler
        )
    }

    /// Returns boolean value indicating whether the source with provided id is loaded.
    ///  - Parameters:
    ///    - id: The id of the source.
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func isSourceLoaded(
        id: String,
        completionHandler: ((Result<Bool, MTError>) -> Void)? = nil
    ) {
        runCommandWithBoolReturnValue(
            IsSourceLoaded(
                sourceId: id
            ),
            completion: completionHandler
        )
    }

    /// Returns boolean value indicating whether all tiles required for the current viewport are loaded.
    ///  - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func areTilesLoaded(
        completionHandler: ((Result<Bool, MTError>) -> Void)? = nil
    ) {
        runCommandWithBoolReturnValue(
            AreTilesLoaded(),
            completion: completionHandler
        )
    }

    /// Returns boolean value indicating whether the map is fully loaded.
    ///  - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func isMapLoaded(
        completionHandler: ((Result<Bool, MTError>) -> Void)? = nil
    ) {
        runCommandWithBoolReturnValue(
            IsMapLoaded(),
            completion: completionHandler
        )
    }

    /// Awaits for _this_ Map instance to be "loaded"
    /// If _this_ Map instance is already loaded, it resolves directly,
    /// otherwise, it resolves as a result of the "load" event.
    ///  - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func onLoadAsync(
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(
            OnLoadAsync(),
            completion: completionHandler
        )
    }

    /// Awaits for _this_ Map instance to be "ready"
    /// If _this_ Map instance is already ready, it resolves directly,
    /// otherwise, it resolves as a result of the "ready" event.
    ///  - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func onReadyAsync(
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(
            OnReadyAsync(),
            completion: completionHandler
        )
    }

    /// Awaits for _this_ Map instance to be "loaded" as well as with terrain being non-null for the first time
    /// If _this_ Map instance is already loaded with terrain, it resolves directly,
    /// otherwise, it resolves as a result of the "loadWithTerrain" event.
    ///  - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func onLoadWithTerrainAsync(
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(
            OnLoadWithTerrainAsync(),
            completion: completionHandler
        )
    }

    /// Returns true when no ongoing operations remain and all sources/tiles are loaded.
    ///  - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func loaded(
        completionHandler: ((Result<Bool, MTError>) -> Void)? = nil
    ) {
        runCommandWithBoolReturnValue(
            Loaded(),
            completion: completionHandler
        )
    }

    /// Returns boolean value indicating whether the style is fully loaded.
    ///
    /// Use this method to check style readiness before manipulating layers or sources programmatically.
    ///  - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func isStyleLoaded(
        completionHandler: ((Result<Bool, MTError>) -> Void)? = nil
    ) {
        runCommandWithBoolReturnValue(
            IsStyleLoaded(),
            completion: completionHandler
        )
    }

    /// Returns boolean value indicating whether the map renders world copies.
    ///  - Parameters:
    ///    - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getRenderWorldCopies(
        completionHandler: ((Result<Bool, MTError>) -> Void)? = nil
    ) {
        runCommandWithBoolReturnValue(
            GetRenderWorldCopies(),
            completion: completionHandler
        )
    }

    package func getId(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetIdForReferenceStyle(
                referenceStyle: referenceStyle
            ),
            completion: completionHandler
        )
    }

    package func getId(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetIdForStyleVariant(styleVariant: styleVariant),
            completion: completionHandler
        )
    }

    package func getName(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetNameForReferenceStyle(referenceStyle: referenceStyle),
            completion: completionHandler
        )
    }

    package func getName(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetNameForStyleVariant(styleVariant: styleVariant),
            completion: completionHandler
        )
    }

    package func getDescription(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetDescriptionForReferenceStyle(referenceStyle: referenceStyle),
            completion: completionHandler
        )
    }

    package func getDescription(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetDescriptionForStyleVariant(styleVariant: styleVariant),
            completion: completionHandler
        )
    }

    package func getFullName(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetFullNameForReferenceStyle(referenceStyle: referenceStyle),
            completion: completionHandler
        )
    }

    package func getFullName(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetFullNameForStyleVariant(styleVariant: styleVariant),
            completion: completionHandler
        )
    }

    package func getImageURL(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetImageURLForReferenceStyle(referenceStyle: referenceStyle),
            completion: completionHandler
        )
    }

    package func getImageURL(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetImageURLForStyleVariant(styleVariant: styleVariant),
            completion: completionHandler
        )
    }

    package func getExpandedStyleURL(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetExpandedStyleURLForReferenceStyle(referenceStyle: referenceStyle),
            completion: completionHandler
        )
    }

    package func getExpandedStyleURL(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetExpandedStyleURLForStyleVariant(styleVariant: styleVariant),
            completion: completionHandler
        )
    }

    package func getType(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetTypeForReferenceStyle(referenceStyle: referenceStyle),
            completion: completionHandler
        )
    }

    package func getType(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        runCommandWithStringReturnValue(
            GetTypeForStyleVariant(styleVariant: styleVariant),
            completion: completionHandler
        )
    }

    package func addSource(_ source: MTSource, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(AddSource(source: source), completion: completionHandler)
    }

    package func removeSource(_ source: MTSource, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(RemoveSource(source: source), completion: completionHandler)
    }

    package func addLayer(_ layer: MTLayer, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(AddLayer(layer: layer), completion: completionHandler)
    }

    package func addLayers(_ layers: [MTLayer], completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(AddLayers(layers: layers), completion: completionHandler)
    }

    package func removeLayer(_ layer: MTLayer, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(RemoveLayer(layer: layer), completion: completionHandler)
    }

    package func removeLayers(_ layers: [MTLayer], completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(RemoveLayers(layers: layers), completion: completionHandler)
    }

    package func moveLayer(
        id: String,
        beforeId: String? = nil,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(MoveLayer(id: id, beforeId: beforeId), completion: completionHandler)
    }

    /// Sets min/max zoom levels at which a layer is rendered.
    /// - Parameters:
    ///   - layerId: Identifier of the target layer.
    ///   - minzoom: The minimum zoom level.
    ///   - maxzoom: The maximum zoom level.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setLayerZoomRange(
        forLayerId layerId: String,
        minzoom: Double,
        maxzoom: Double,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(
            SetLayerZoomRange(layerId: layerId, minzoom: minzoom, maxzoom: maxzoom),
            completion: completionHandler
        )
    }

    // MARK: - Style property setters

    package func setFilter(
        forLayerId layerId: String,
        filter: MTPropertyValue,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetFilter(layerId: layerId, filter: filter), completion: completionHandler)
    }

    package func setLayoutProperty(
        forLayerId layerId: String,
        name: String,
        value: MTPropertyValue,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetLayoutProperty(layerId: layerId, name: name, value: value), completion: completionHandler)
    }

    package func setPaintProperty(
        forLayerId layerId: String,
        name: String,
        value: MTPropertyValue,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetPaintProperty(layerId: layerId, name: name, value: value), completion: completionHandler)
    }

    // MARK: - Typed property setters (overloads)
    /// Sets a symbol layout property using a typed key.
    /// - Parameters:
    ///   - layerId: Identifier of the target layer.
    ///   - property: Typed symbol layout property key.
    ///   - value: Property value or expression.
    ///   - completionHandler: Optional completion handler.
    package func setLayoutProperty(
        forLayerId layerId: String,
        property: MTSymbolLayoutProperty,
        value: MTPropertyValue,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        setLayoutProperty(
            forLayerId: layerId,
            name: property.rawValue,
            value: value,
            completionHandler: completionHandler
        )
    }

    /// Sets a circle paint property using a typed key.
    /// - Parameters:
    ///   - layerId: Identifier of the target layer.
    ///   - property: Typed circle paint property key.
    ///   - value: Property value or expression.
    ///   - completionHandler: Optional completion handler.
    package func setPaintProperty(
        forLayerId layerId: String,
        property: MTCirclePaintProperty,
        value: MTPropertyValue,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        setPaintProperty(
            forLayerId: layerId,
            name: property.rawValue,
            value: value,
            completionHandler: completionHandler
        )
    }

    /// Sets a symbol paint property using a typed key.
    /// - Parameters:
    ///   - layerId: Identifier of the target layer.
    ///   - property: Typed symbol paint property key.
    ///   - value: Property value or expression.
    ///   - completionHandler: Optional completion handler.
    package func setPaintProperty(
        forLayerId layerId: String,
        property: MTSymbolPaintProperty,
        value: MTPropertyValue,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        setPaintProperty(
            forLayerId: layerId,
            name: property.rawValue,
            value: value,
            completionHandler: completionHandler
        )
    }

    package func setDraggable(
        _ draggable: Bool,
        to marker: MTMarker,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetMarkerDraggable(marker: marker, draggable: draggable), completion: completionHandler)
    }

    package func setOffset(
        _ offset: Double,
        to marker: MTMarker,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetMarkerOffset(marker: marker, offset: offset), completion: completionHandler)
    }

    package func setRotation(
        _ rotation: Double,
        to marker: MTMarker,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetMarkerRotation(marker: marker, rotation: rotation), completion: completionHandler)
    }

    package func setRotationAlignment(
        _ alignment: MTMarkerRotationAlignment,
        to marker: MTMarker,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetMarkerRotationAlignment(marker: marker, alignment: alignment), completion: completionHandler)
    }

    package func togglePopup(
        for marker: MTMarker,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(ToggleMarkerPopup(marker: marker), completion: completionHandler)
    }

    package func setCoordinatesTo(_ marker: MTMarker, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(SetCoordinatesToMarker(marker: marker), completion: completionHandler)
    }

    package func setCoordinatesTo(_ popup: MTTextPopup, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(SetCoordinatesToTextPopup(popup: popup), completion: completionHandler)
    }

    package func setMaxWidth(
        _ maxWidth: Double,
        to popup: MTTextPopup,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetMaxWidthToTextPopup(popup: popup, maxWidth: maxWidth), completion: completionHandler)
    }

    package func setOffset(
        _ offset: Double,
        to popup: MTTextPopup,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetOffsetToTextPopup(popup: popup, offset: offset), completion: completionHandler)
    }

    package func setSubpixelPositioning(
        _ isEnabled: Bool,
        for popup: MTTextPopup,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(
            SetSubpixelPositioningToTextPopup(popup: popup, isEnabled: isEnabled),
            completion: completionHandler
        )
    }

    package func setCloseButton(
        _ isVisible: Bool,
        for popup: MTTextPopup,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(
            SetCloseButtonToTextPopup(popup: popup, isVisible: isVisible),
            completion: completionHandler
        )
    }

    package func setCloseOnClick(
        _ isEnabled: Bool,
        for popup: MTTextPopup,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(
            SetCloseOnClickToTextPopup(popup: popup, isEnabled: isEnabled),
            completion: completionHandler
        )
    }

    package func setCloseOnMove(
        _ isEnabled: Bool,
        for popup: MTTextPopup,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(
            SetCloseOnMoveToTextPopup(popup: popup, isEnabled: isEnabled),
            completion: completionHandler
        )
    }

    package func setFocusAfterOpen(
        _ isEnabled: Bool,
        for popup: MTTextPopup,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(
            SetFocusAfterOpenToTextPopup(popup: popup, isEnabled: isEnabled),
            completion: completionHandler
        )
    }

    package func setAnchor(
        _ anchor: MTAnchor?,
        to popup: MTTextPopup,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetAnchorToTextPopup(popup: popup, anchor: anchor), completion: completionHandler)
    }

    package func setText(
        _ text: String,
        to popup: MTTextPopup,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetTextToTextPopup(popup: popup, text: text), completion: completionHandler)
    }

    package func trackPointer(
        for popup: MTTextPopup,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(TrackTextPopupPointer(popup: popup), completion: completionHandler)
    }

    package func open(
        _ popup: MTTextPopup,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(OpenTextPopup(popup: popup), completion: completionHandler)
    }

    package func close(
        _ popup: MTTextPopup,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(CloseTextPopup(popup: popup), completion: completionHandler)
    }

    package func setURL(url: URL, to source: MTSource, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(SetUrlToSource(url: url, source: source), completion: completionHandler)
    }

    package func setData(data: URL, to source: MTSource, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(SetDataToSource(data: data, source: source), completion: completionHandler)
    }

    package func setTiles(
        tiles: [URL],
        to source: MTSource,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetTilesToSource(tiles: tiles, source: source), completion: completionHandler)
    }

    // MARK: - Image source helpers
    package func setCoordinates(
        _ coordinates: [CLLocationCoordinate2D],
        to source: MTImageSource,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        let coords = coordinates.map { [$0.longitude, $0.latitude] }
        runCommand(SetCoordinatesToImageSource(source: source, coordinates: coords), completion: completionHandler)
    }

    package func updateImage(
        url: URL,
        coordinates: [CLLocationCoordinate2D],
        to source: MTImageSource,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        let coords = coordinates.map { [$0.longitude, $0.latitude] }
        runCommand(
            UpdateImageInSource(source: source, url: url, coordinates: coords),
            completion: completionHandler
        )
    }

    // MARK: - Video source helpers
    package func setCoordinates(
        _ coordinates: [CLLocationCoordinate2D],
        to source: MTVideoSource,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        let coords = coordinates.map { [$0.longitude, $0.latitude] }
        runCommand(SetCoordinatesToVideoSource(source: source, coordinates: coords), completion: completionHandler)
    }

    // Control playback on a video source
    package func play(_ source: MTVideoSource, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(PlayVideoSource(source: source), completion: completionHandler)
    }

    package func pause(_ source: MTVideoSource, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        runCommand(PauseVideoSource(source: source), completion: completionHandler)
    }

    package func seek(
        _ source: MTVideoSource,
        to seconds: Double,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SeekVideoSource(source: source, seconds: seconds), completion: completionHandler)
    }

    /// Returns the filter applied to the specified layer.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getFilter(
        layerId: String,
        completionHandler: @escaping (Result<MTPropertyValue?, MTError>) -> Void
    ) {
        runCommandWithStringReturnValue(GetFilter(layerId: layerId)) { result in
            switch result {
            case .success(let jsonString):
                if jsonString == "null" {
                    completionHandler(.success(nil))
                } else {
                    completionHandler(.success(MTPropertyValue.from(jsonString: jsonString)))
                }
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Returns the map's glyphs URL.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getGlyphs(completionHandler: @escaping (Result<String?, MTError>) -> Void) {
        runCommandWithStringReturnValue(GetGlyphs()) { result in
            switch result {
            case .success(let str):
                completionHandler(.success(str == "null" ? nil : str))
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Returns an array of layer IDs representing the current layer order.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getLayersOrder(completionHandler: @escaping (Result<[String], MTError>) -> Void) {
        runCommandWithStringReturnValue(GetLayersOrder()) { result in
            switch result {
            case .success(let jsonString):
                if let data = jsonString.data(using: .utf8),
                    let array = try? JSONDecoder().decode([String].self, from: data) {
                    completionHandler(.success(array))
                } else {
                    completionHandler(.failure(.unknown(description: "Failed to parse layers order")))
                }
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Returns the value of a layout property in the specified layer.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getLayoutProperty(
        layerId: String,
        name: String,
        completionHandler: @escaping (Result<MTPropertyValue?, MTError>) -> Void
    ) {
        runCommandWithStringReturnValue(GetLayoutProperty(layerId: layerId, name: name)) { result in
            switch result {
            case .success(let jsonString):
                if jsonString == "null" {
                    completionHandler(.success(nil))
                } else {
                    completionHandler(.success(MTPropertyValue.from(jsonString: jsonString)))
                }
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Returns the map's light configuration.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getLight(completionHandler: @escaping (Result<MTLight?, MTError>) -> Void) {
        runCommandWithStringReturnValue(GetLight()) { result in
            switch result {
            case .success(let jsonString):
                if jsonString == "null" {
                    completionHandler(.success(nil))
                } else if let data = jsonString.data(using: .utf8),
                    let light = try? JSONDecoder().decode(MTLight.self, from: data) {
                    completionHandler(.success(light))
                } else {
                    completionHandler(.failure(.unknown(description: "Failed to parse light")))
                }
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Returns the value of a paint property in the specified layer.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getPaintProperty(
        layerId: String,
        name: String,
        completionHandler: @escaping (Result<MTPropertyValue?, MTError>) -> Void
    ) {
        runCommandWithStringReturnValue(GetPaintProperty(layerId: layerId, name: name)) { result in
            switch result {
            case .success(let jsonString):
                if jsonString == "null" {
                    completionHandler(.success(nil))
                } else {
                    completionHandler(.success(MTPropertyValue.from(jsonString: jsonString)))
                }
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Returns the sky configuration.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getSky(completionHandler: @escaping (Result<MTSky?, MTError>) -> Void) {
        runCommandWithStringReturnValue(GetSky()) { result in
            switch result {
            case .success(let jsonString):
                if jsonString == "null" {
                    completionHandler(.success(nil))
                } else if let data = jsonString.data(using: .utf8),
                    let sky = try? JSONDecoder().decode(MTSky.self, from: data) {
                    completionHandler(.success(sky))
                } else {
                    completionHandler(.failure(.unknown(description: "Failed to parse sky")))
                }
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Returns the source with the given ID.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getSource(id: String, completionHandler: @escaping (Result<String?, MTError>) -> Void) {
        runCommandWithStringReturnValue(GetSource(id: id)) { result in
            switch result {
            case .success(let str):
                completionHandler(.success(str == "null" ? nil : str))
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Returns the map's sprite URL.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getSprite(completionHandler: @escaping (Result<String?, MTError>) -> Void) {
        runCommandWithStringReturnValue(GetSprite()) { result in
            switch result {
            case .success(let str):
                // Note: The sprite could be a single string or an array of objects.
                // We just return the stringified JSON.
                completionHandler(.success(str == "null" ? nil : str))
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Returns the current map style.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getStyle(completionHandler: @escaping (Result<String?, MTError>) -> Void) {
        runCommandWithStringReturnValue(GetStyle()) { result in
            switch result {
            case .success(let str):
                completionHandler(.success(str == "null" ? nil : str))
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Returns the 3D terrain specification.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getTerrain(completionHandler: @escaping (Result<MTTerrain?, MTError>) -> Void) {
        runCommandWithStringReturnValue(GetTerrain()) { result in
            switch result {
            case .success(let jsonString):
                if jsonString == "null" {
                    completionHandler(.success(nil))
                } else if let data = jsonString.data(using: .utf8),
                    let terrain = try? JSONDecoder().decode(MTTerrain.self, from: data) {
                    completionHandler(.success(terrain))
                } else {
                    completionHandler(.failure(.unknown(description: "Failed to parse terrain")))
                }
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Returns the current terrain exaggeration.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getTerrainExaggeration(completionHandler: @escaping (Result<Double, MTError>) -> Void) {
        runCommandWithDoubleReturnValue(GetTerrainExaggeration(), completion: completionHandler)
    }

    /// Returns the vertical field of view in degrees.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getVerticalFieldOfView(completionHandler: @escaping (Result<Double, MTError>) -> Void) {
        runCommandWithDoubleReturnValue(GetVerticalFieldOfView(), completion: completionHandler)
    }

    /// Returns whether the language is updated.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func isLanguageUpdated(completionHandler: @escaping (Result<Bool, MTError>) -> Void) {
        runCommandWithBoolReturnValue(IsLanguageUpdated(), completion: completionHandler)
    }
}

// Concurrency: style property setters
extension MTMapView {
    /// Sets min/max zoom levels at which a layer is rendered.
    /// - Parameters:
    ///   - layerId: Identifier of the target layer.
    ///   - minzoom: The minimum zoom level.
    ///   - maxzoom: The maximum zoom level.
    public func setLayerZoomRange(forLayerId layerId: String, minzoom: Double, maxzoom: Double) async {
        await withCheckedContinuation { continuation in
            setLayerZoomRange(forLayerId: layerId, minzoom: minzoom, maxzoom: maxzoom) { _ in
                continuation.resume()
            }
        }
    }

    public func setFilter(forLayerId layerId: String, filter: MTPropertyValue) async {
        await withCheckedContinuation { continuation in
            setFilter(forLayerId: layerId, filter: filter) { _ in
                continuation.resume()
            }
        }
    }

    public func setLayoutProperty(forLayerId layerId: String, name: String, value: MTPropertyValue) async {
        await withCheckedContinuation { continuation in
            setLayoutProperty(forLayerId: layerId, name: name, value: value) { _ in
                continuation.resume()
            }
        }
    }

    public func setPaintProperty(forLayerId layerId: String, name: String, value: MTPropertyValue) async {
        await withCheckedContinuation { continuation in
            setPaintProperty(forLayerId: layerId, name: name, value: value) { _ in
                continuation.resume()
            }
        }
    }

    // MARK: - Typed property setters (async)
    /// Sets a symbol layout property using a typed key (async).
    /// - Parameters:
    ///   - layerId: Identifier of the target layer.
    ///   - property: Typed symbol layout property key.
    ///   - value: Property value or expression.
    public func setLayoutProperty(
        forLayerId layerId: String,
        property: MTSymbolLayoutProperty,
        value: MTPropertyValue
    ) async {
        await setLayoutProperty(forLayerId: layerId, name: property.rawValue, value: value)
    }

    /// Sets a circle paint property using a typed key (async).
    /// - Parameters:
    ///   - layerId: Identifier of the target layer.
    ///   - property: Typed circle paint property key.
    ///   - value: Property value or expression.
    public func setPaintProperty(
        forLayerId layerId: String,
        property: MTCirclePaintProperty,
        value: MTPropertyValue
    ) async {
        await setPaintProperty(forLayerId: layerId, name: property.rawValue, value: value)
    }

    /// Sets a symbol paint property using a typed key (async).
    /// - Parameters:
    ///   - layerId: Identifier of the target layer.
    ///   - property: Typed symbol paint property key.
    ///   - value: Property value or expression.
    public func setPaintProperty(
        forLayerId layerId: String,
        property: MTSymbolPaintProperty,
        value: MTPropertyValue
    ) async {
        await setPaintProperty(forLayerId: layerId, name: property.rawValue, value: value)
    }
}

// Concurrency
extension MTMapView {
    /// Sets the value of the style's glyphs property.
    /// - Parameters:
    ///   - url: URL of the Glyph
    ///   - options: Supporting type to add validation to another style related type.
    public func setGlyphs(url: URL, options: MTStyleSetterOptions?) async {
        await withCheckedContinuation { continuation in
            setGlyphs(url: url, options: options) { _ in
                continuation.resume()
            }
        }
    }

    /// Sets the map labels language.
    ///
    /// The language generally depends on the style. Whenever a label is not supported in the defined language,
    /// it falls back to MTLanguage.latin.
    /// - Parameters:
    ///   - language: The language to be applied.
    public func setLanguage(_ language: MTLanguage) async {
        await withCheckedContinuation { continuation in
            setLanguage(language) { _ in
                continuation.resume()
            }
        }
    }

    /// Sets the map labels secondary language.
    ///
    /// - Parameters:
    ///   - language: The language to be applied.
    public func setSecondaryLanguage(_ language: MTLanguage) async {
        await withCheckedContinuation { continuation in
            setSecondaryLanguage(language) { _ in
                continuation.resume()
            }
        }
    }

    public func setSprite(_ url: URL) async {
        await withCheckedContinuation { continuation in
            setSprite(url) { _ in
                continuation.resume()
            }
        }
    }

    /// Sets the any combination of light values.
    /// - Parameters:
    ///   - light: Light properties to set.
    ///   - options: Supporting type to add validation to another style related type.
    public func setLight(_ light: MTLight, options: MTStyleSetterOptions?) async {
        await withCheckedContinuation { continuation in
            setLight(light, options: options) { _ in
                continuation.resume()
            }
        }
    }

    /// Sets the sky configuration for the map.
    /// - Parameters:
    ///   - sky: Sky definition.
    ///   - options: Supporting type to add validation to another style related type.
    public func setSky(_ sky: MTSky, options: MTStyleSetterOptions?) async {
        await withCheckedContinuation { continuation in
            setSky(sky, options: options) { _ in
                continuation.resume()
            }
        }
    }

    /// Sets the space background for globe projection (cubemap/spacebox).
    /// - Parameters:
    ///   - space: Space configuration or a boolean to enable default.
    /// - Note: Make sure space is enabled and projection is set to Globe before initializing the map via MTMapOptions.
    public func setSpace(_ space: MTSpaceOption) async {
        await withCheckedContinuation { continuation in
            setSpace(space) { _ in
                continuation.resume()
            }
        }
    }

    /// Sets the state of shouldRenderWorldCopies.
    ///
    /// If true , multiple copies of the world will be rendered side by side beyond -180 and 180 degrees longitude.
    /// If set to false:
    /// When the map is zoomed out far enough that a single representation of the world does not
    /// fill the map's entire container, there will be blank space beyond 180 and -180 degrees longitude.
    /// When the map is zoomed out far enough that a single representation of the world does not fill the
    /// map's entire container, there will be blank space beyond 180 and -180 degrees longitude.
    /// Features that cross 180 and -180 degrees longitude will be cut in two (with one portion on
    /// the right edge of the map and the other on the left edge of the map) at every zoom level.
    ///  - Parameters:
    ///     - shouldRenderWorldCopies: Boolean indicating whether world copies should be rendered.
    public func setShouldRenderWorldCopies(_ shouldRenderWorldCopies: Bool) async {
        await withCheckedContinuation { continuation in
            setShouldRenderWorldCopies(shouldRenderWorldCopies) { _ in
                continuation.resume()
            }
        }
    }

    /// Registers an image with the current style so it can be referenced by layers and annotations.
    /// - Parameters:
    ///   - name: Unique identifier for the image.
    ///   - image: Image to register.
    ///   - options: Additional configuration that controls how the image is rendered.
    public func addImage(name: String, image: UIImage, options: MTStyleImageOptions? = nil) async {
        await withCheckedContinuation { continuation in
            addImage(name: name, image: image, options: options) { _ in
                continuation.resume()
            }
        }
    }

    /// Removes a previously added image by name.
    /// Use to clean up icons no longer referenced by layers.
    /// - Parameters:
    ///   - name: Unique identifier for the image to remove.
    public func removeImage(name: String) async {
        await withCheckedContinuation { continuation in
            removeImage(name: name) { _ in
                continuation.resume()
            }
        }
    }

    /// Checks whether an image exists.
    /// - Parameters:
    ///   - id: The ID of the image.
    public func hasImage(id: String) async -> Bool {
        await withCheckedContinuation { continuation in
            hasImage(id: id) { result in
                switch result {
                case .success(let value):
                    continuation.resume(returning: value)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    /// Lists all images in the style.
    public func listImages() async -> [String] {
        await withCheckedContinuation { continuation in
            listImages { result in
                switch result {
                case .success(let value):
                    continuation.resume(returning: value)
                case .failure:
                    continuation.resume(returning: [])
                }
            }
        }
    }

    /// Updates an image in a style.
    /// - Parameters:
    ///   - name: Unique identifier for the image to update.
    ///   - image: New image to set.
    public func updateImage(name: String, image: UIImage) async {
        await withCheckedContinuation { continuation in
            updateImage(name: name, image: image) { _ in
                continuation.resume()
            }
        }
    }

    /// Registers a sprite with the current style so it can be referenced by layers and annotations.
    /// - Parameters:
    ///   - id: Unique identifier for the sprite.
    ///   - url: URL pointing to the sprite resource.
    public func addSprite(id: String, url: URL) async {
        await withCheckedContinuation { continuation in
            addSprite(id: id, url: url) { _ in
                continuation.resume()
            }
        }
    }

    /// Removes a sprite from the current style.
    /// Use to detach a sprite and free related resources.
    /// - Parameters:
    ///   - id: Unique identifier for the sprite.
    public func removeSprite(id: String) async {
        await withCheckedContinuation { continuation in
            removeSprite(id: id) { _ in
                continuation.resume()
            }
        }
    }

    /// Adds a marker to the map.
    /// - Parameters:
    ///    - marker: Marker to be added to the map.
    public func addMarker(_ marker: MTMarker) async {
        await withCheckedContinuation { continuation in
            addMarker(marker) { _ in
                continuation.resume()
            }
        }
    }

    /// Adds multiple markers to the map.
    ///
    /// Batch adding is preferred way of adding multiple markers to the map.
    /// - Parameters:
    ///    - markers: Markers to be added to the map.
    ///    - withSingleIcon: Optional single image to use for all markers.
    public func addMarkers(_ markers: [MTMarker], withSingleIcon: UIImage?) async {
        await withCheckedContinuation { continuation in
            addMarkers(markers, withSingleIcon: withSingleIcon) { _ in
                continuation.resume()
            }
        }
    }

    /// Removes a marker from the map.
    /// - Parameters:
    ///    - marker: Marker to be removed from the map.
    public func removeMarker(_ marker: MTMarker) async {
        await withCheckedContinuation { continuation in
            removeMarker(marker) { _ in
                continuation.resume()
            }
        }
    }

    /// Removes multiple markers from the map.
    ///
    /// Batch removing is preferred way of removing multiple markers from the map.
    /// - Parameters:
    ///    - markers: Markers to be removed from the map.
    public func removeMarkers(_ markers: [MTMarker]) async {
        await withCheckedContinuation { continuation in
            removeMarkers(markers) { _ in
                continuation.resume()
            }
        }
    }

    /// Adds a text popup to the map.
    /// - Parameters:
    ///    - popup: Popup to be added to the map.
    public func addTextPopup(_ popup: MTTextPopup) async {
        await withCheckedContinuation { continuation in
            addTextPopup(popup) { _ in
                continuation.resume()
            }
        }
    }

    /// Removes a text popup from the map.
    /// - Parameters:
    ///    - marker: Popup to be removed from the map.
    public func removeTextPopup(_ popup: MTTextPopup) async {
        await withCheckedContinuation { continuation in
            removeTextPopup(popup) { _ in
                continuation.resume()
            }
        }
    }

    /// Returns the projection currently active on the map.
    public func getProjection() async -> MTProjectionType {
        await withCheckedContinuation { continuation in
            getProjection { [weak self] result in
                switch result {
                case .success(let projection):
                    continuation.resume(returning: projection)
                case .failure:
                    let fallback = self?.options?.projection ?? .mercator
                    continuation.resume(returning: fallback)
                }
            }
        }
    }

    /// Enables the globe projection visualization.
    public func enableGlobeProjection() async {
        await withCheckedContinuation { continuation in
            enableGlobeProjection { _ in
                continuation.resume()
            }
        }
    }

    /// Enables the mercator projection visualization.
    public func enableMercatorProjection() async {
        await withCheckedContinuation { continuation in
            enableMercatorProjection { _ in
                continuation.resume()
            }
        }
    }

    /// Returns true if the current projection is globe; otherwise false.
    public func isGlobeProjection() async -> Bool {
        await withCheckedContinuation { continuation in
            isGlobeProjection { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    /// Enables the 3D terrain visualization.
    /// - Parameters:
    ///    - exaggerationFactor: Factor for volume boosting.
    /// - Note: Default is 1.
    public func enableTerrain(exaggerationFactor: Double = 1.0) async {
        await withCheckedContinuation { continuation in
            enableTerrain(exaggerationFactor: exaggerationFactor) { _ in
                continuation.resume()
            }
        }
    }

    /// Disables  the 3D terrain visualization.
    public func disableTerrain() async {
        await withCheckedContinuation { continuation in
            disableTerrain { _ in
                continuation.resume()
            }
        }
    }

    /// Sets the terrain exaggeration.
    /// - Parameters:
    ///    - exaggeration: The new exaggeration factor.
    ///    - animate: Whether to animate the transition. Defaults to `true`.
    public func setTerrainExaggeration(_ exaggeration: Double, animate: Bool = true) async {
        await withCheckedContinuation { continuation in
            setTerrainExaggeration(exaggeration, animate: animate) { _ in
                continuation.resume()
            }
        }
    }

    /// Sets the animation duration of the terrain transitions.
    /// - Parameters:
    ///    - duration: The duration in milliseconds.
    public func setTerrainAnimationDuration(_ duration: Double) async {
        await withCheckedContinuation { continuation in
            setTerrainAnimationDuration(duration) { _ in
                continuation.resume()
            }
        }
    }

    /// Sets the 3D terrain on the map.
    /// - Parameters:
    ///    - sourceId: The ID of the terrain source.
    ///    - exaggeration: Factor for volume boosting.
    public func setTerrain(sourceId: String, exaggeration: Double? = nil) async {
        await withCheckedContinuation { continuation in
            setTerrain(sourceId: sourceId, exaggeration: exaggeration) { _ in
                continuation.resume()
            }
        }
    }

    /// Removes the 3D terrain from the map.
    public func setTerrain() async {
        await withCheckedContinuation { continuation in
            setTerrain { _ in
                continuation.resume()
            }
        }
    }

    /// Returns true if 3D terrain visualization is enabled.
    public func hasTerrain() async -> Bool {
        await withCheckedContinuation { continuation in
            hasTerrain { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    /// Sets the map's vertical field of view, in degrees.
    ///
    /// The internal camera has a default vertical field of view of a wide ~36.86 degrees. In globe mode,
    /// such a large FOV reduces the amount of the Earth that can be seen at once and exaggerates
    /// the central part, comparably to a fisheye lens. In many cases, a narrower FOV is preferable.
    ///  - Parameters:
    ///    - degrees: The vertical field of view to set, in degrees (0-180).
    ///  - Note: Default is 36.87.
    public func setVerticalFieldOfView(degrees: Double = 36.87) async {
        await withCheckedContinuation { continuation in
            setVerticalFieldOfView(degrees: degrees) { _ in
                continuation.resume()
            }
        }
    }

    /// Sets the atmospheric halo (glow) around the globe.
    /// - Parameters:
    ///   - halo: Halo configuration or a boolean to enable default.
    /// - Note: Make sure halo is enabled and projection is set to Globe before initializing the map via MTMapOptions.
    public func setHalo(_ halo: MTHaloOption) async {
        await withCheckedContinuation { continuation in
            setHalo(halo) { _ in
                continuation.resume()
            }
        }
    }

    /// Disables state transitions/animations for halo updates.
    public func disableHaloAnimations() async {
        await withCheckedContinuation { continuation in
            disableHaloAnimations { _ in
                continuation.resume()
            }
        }
    }

    /// Disables state transitions/animations for space updates.
    public func disableSpaceAnimations() async {
        await withCheckedContinuation { continuation in
            disableSpaceAnimations { _ in
                continuation.resume()
            }
        }
    }

    /// Returns boolean value indicating whether the source with provided id is loaded.
    ///  - Parameters:
    ///    - id: The id of the source.
    public func isSourceLoaded(id: String) async -> Bool {
        await withCheckedContinuation { continuation in
            isSourceLoaded(id: id) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    /// Returns boolean value indicating whether all tiles required for the current viewport are loaded.
    public func areTilesLoaded() async -> Bool {
        await withCheckedContinuation { continuation in
            areTilesLoaded { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    /// Returns boolean value indicating whether the map is fully loaded.
    public func isMapLoaded() async -> Bool {
        await withCheckedContinuation { continuation in
            isMapLoaded { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    /// Awaits for _this_ Map instance to be "loaded"
    /// If _this_ Map instance is already loaded, it resolves directly,
    /// otherwise, it resolves as a result of the "load" event.
    public func onLoadAsync() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            onLoadAsync { result in
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    /// Awaits for _this_ Map instance to be "ready"
    /// If _this_ Map instance is already ready, it resolves directly,
    /// otherwise, it resolves as a result of the "ready" event.
    public func onReadyAsync() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            onReadyAsync { result in
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    /// Awaits for _this_ Map instance to be "loaded" as well as with terrain being non-null for the first time
    /// If _this_ Map instance is already loaded with terrain, it resolves directly,
    /// otherwise, it resolves as a result of the "loadWithTerrain" event.
    public func onLoadWithTerrainAsync() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            onLoadWithTerrainAsync { result in
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    /// Returns true when no ongoing operations remain and all sources/tiles are loaded.
    public func loaded() async -> Bool {
        await withCheckedContinuation { continuation in
            loaded { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    /// Returns boolean value indicating whether the style is fully loaded.
    ///
    /// Use this method to check style readiness before manipulating layers or sources programmatically.
    public func isStyleLoaded() async -> Bool {
        await withCheckedContinuation { continuation in
            isStyleLoaded { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    /// Returns boolean value indicating whether the map renders world copies.
    public func getRenderWorldCopies() async -> Bool {
        await withCheckedContinuation { continuation in
            getRenderWorldCopies { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    package func setURL(url: URL, to source: MTSource) async {
        await withCheckedContinuation { continuation in
            setURL(url: url, to: source) { _ in
                continuation.resume()
            }
        }
    }

    package func setData(data: URL, to source: MTSource) async {
        await withCheckedContinuation { continuation in
            setData(data: data, to: source) { _ in
                continuation.resume()
            }
        }
    }

    package func setTiles(tiles: [URL], to source: MTSource) async {
        await withCheckedContinuation { continuation in
            setTiles(tiles: tiles, to: source) { _ in
                continuation.resume()
            }
        }
    }

    /// Returns the filter applied to the specified layer.
    public func getFilter(layerId: String) async -> MTPropertyValue? {
        await withCheckedContinuation { continuation in
            getFilter(layerId: layerId) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    /// Returns the map's glyphs URL.
    public func getGlyphs() async -> String? {
        await withCheckedContinuation { continuation in
            getGlyphs { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    /// Returns an array of layer IDs representing the current layer order.
    public func getLayersOrder() async -> [String] {
        await withCheckedContinuation { continuation in
            getLayersOrder { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: [])
                }
            }
        }
    }

    /// Returns the value of a layout property in the specified layer.
    public func getLayoutProperty(layerId: String, name: String) async -> MTPropertyValue? {
        await withCheckedContinuation { continuation in
            getLayoutProperty(layerId: layerId, name: name) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    /// Returns the map's light configuration.
    public func getLight() async -> MTLight? {
        await withCheckedContinuation { continuation in
            getLight { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    /// Returns the value of a paint property in the specified layer.
    public func getPaintProperty(layerId: String, name: String) async -> MTPropertyValue? {
        await withCheckedContinuation { continuation in
            getPaintProperty(layerId: layerId, name: name) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    /// Returns the sky configuration.
    public func getSky() async -> MTSky? {
        await withCheckedContinuation { continuation in
            getSky { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    /// Returns the source with the given ID.
    public func getSource(id: String) async -> String? {
        await withCheckedContinuation { continuation in
            getSource(id: id) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    /// Returns the map's sprite URL.
    public func getSprite() async -> String? {
        await withCheckedContinuation { continuation in
            getSprite { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    /// Returns the current map style.
    public func getStyle() async -> String? {
        await withCheckedContinuation { continuation in
            getStyle { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    /// Returns the 3D terrain specification.
    public func getTerrain() async -> MTTerrain? {
        await withCheckedContinuation { continuation in
            getTerrain { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    /// Returns the current terrain exaggeration.
    public func getTerrainExaggeration() async -> Double {
        await withCheckedContinuation { continuation in
            getTerrainExaggeration { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: 0.0)
                }
            }
        }
    }

    /// Returns the vertical field of view in degrees.
    public func getVerticalFieldOfView() async -> Double {
        await withCheckedContinuation { continuation in
            getVerticalFieldOfView { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: 0.0)
                }
            }
        }
    }

    /// Returns whether the language is updated.
    public func isLanguageUpdated() async -> Bool {
        await withCheckedContinuation { continuation in
            isLanguageUpdated { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: false)
                }
            }
        }
    }

    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setFeatureState(
        _ feature: MTFeatureIdentifier,
        state: [String: MTFeatureStateValue],
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(SetFeatureState(feature: feature, state: state), completion: completionHandler)
    }

    public func setFeatureState(_ feature: MTFeatureIdentifier, state: [String: MTFeatureStateValue]) async {
        await withCheckedContinuation { continuation in
            setFeatureState(feature, state: state) { _ in
                continuation.resume()
            }
        }
    }

    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getFeatureState(
        _ feature: MTFeatureIdentifier,
        completionHandler: @escaping (Result<[String: MTFeatureStateValue]?, MTError>) -> Void
    ) {
        runCommandWithStringReturnValue(GetFeatureState(feature: feature)) { result in
            switch result {
            case .success(let jsonString):
                if let data = jsonString.data(using: .utf8),
                    let state = try? JSONDecoder().decode([String: MTFeatureStateValue].self, from: data) {
                    completionHandler(.success(state))
                } else {
                    completionHandler(.success(nil))
                }
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    public func getFeatureState(_ feature: MTFeatureIdentifier) async -> [String: MTFeatureStateValue]? {
        await withCheckedContinuation { continuation in
            getFeatureState(feature) { result in
                switch result {
                case .success(let state):
                    continuation.resume(returning: state)
                case .failure:
                    continuation.resume(returning: nil)
                }
            }
        }
    }

    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func removeFeatureState(
        _ feature: MTFeatureIdentifier,
        key: String? = nil,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        runCommand(RemoveFeatureState(feature: feature, key: key), completion: completionHandler)
    }

    public func removeFeatureState(_ feature: MTFeatureIdentifier, key: String? = nil) async {
        await withCheckedContinuation { continuation in
            removeFeatureState(feature, key: key) { _ in
                continuation.resume()
            }
        }
    }
}
