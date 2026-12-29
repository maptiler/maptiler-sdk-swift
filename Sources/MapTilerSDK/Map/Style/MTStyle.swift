//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTStyle.swift
//  MapTilerSDK
//

import Foundation

struct StyleTask {
    let name: String
    let execute: () -> Void
}

/// The proxy object for the current map style.
///
/// Set of convenience methods for style, sources and layers manipulation.
/// MTStyle is nil until map loading is complete.
/// Since it is loaded asynchronously it should be manipulated only after ``MTEvent.didLoad`` triggers.
@MainActor
public class MTStyle {
    /// Current reference style of the map object.
    public private(set) var referenceStyle: MTMapReferenceStyle = .streets

    /// Current style variant of the map object.
    public private(set) var styleVariant: MTMapStyleVariant?

    internal weak var mapView: MTMapView?
    private var mapSources: [String: any MTSource] = [:]
    private var mapLayers: [String: any MTLayer] = [:]
    private var mapMarkers: [String: MTMarker] = [:]

    var queue: [StyleTask] = []

    package init(
        for mapView: MTMapView,
        with referenceStyle: MTMapReferenceStyle,
        and styleVariant: MTMapStyleVariant?,
        applyStyle: Bool = true
    ) {
        self.mapView = mapView
        self.referenceStyle = referenceStyle
        self.styleVariant = styleVariant

        guard applyStyle else { return }

        Task { [weak self] in
            await self?.setStyle(referenceStyle, styleVariant: styleVariant)
        }
    }

    package func processLayersQueueIfNeeded() {
        queue.forEach { $0.execute() }
        queue.removeAll()
    }

    internal func registerMarker(_ marker: MTMarker) {
        mapMarkers[marker.identifier] = marker
    }

    internal func unregisterMarker(_ identifier: String) {
        mapMarkers.removeValue(forKey: identifier)
    }

    internal func findMarker(identifier: String) -> MTMarker? {
        return mapMarkers[identifier]
    }

    /// Updates the map's style object with a new value.
    ///
    /// Setting the style resets custom sources and layers, so make sure to wait for style to load
    /// (``MTEvent/styleDidUpdate``) before adding them.
    ///   - Parameters:
    ///     - referenceStyle:  Desired reference map style.
    ///     - styleVariant: Optional variant of the reference style.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setStyle(
        _ referenceStyle: MTMapReferenceStyle,
        styleVariant: MTMapStyleVariant?,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        self.referenceStyle = referenceStyle
        self.styleVariant = styleVariant

        // Setting the style drops custom sources and layers on the JS side, keep tracking in sync.
        mapSources.removeAll()
        mapLayers.removeAll()
        queue.removeAll()

        withMapView(completionHandler) { mapView in
            mapView.runCommand(
                SetStyle(
                    referenceStyle: referenceStyle,
                    styleVariant: styleVariant
                ),
                completion: completionHandler
            )
        }
    }

    /// Returns variants for the current reference style if they exist.
    public func getVariantsForCurrentReferenceStyle() -> [MTMapStyleVariant]? {
        return referenceStyle.getVariants()
    }

    /// Returns variants for the provided reference style if they exist.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get variants.
    public func getVariants(for referenceStyle: MTMapReferenceStyle) -> [MTMapStyleVariant]? {
        return referenceStyle.getVariants()
    }

    /// Returns ID of the current reference style.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getIdForCurrentReferenceStyle(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {
        withMapView(completionHandler) { $0.getId(for: referenceStyle, completionHandler: completionHandler) }
    }

    /// Returns ID for the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get id.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getId(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { $0.getId(for: referenceStyle, completionHandler: completionHandler) }
    }

    /// Returns ID of the current style variant, if it exists.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getIdForCurrentStyleVariant(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {
        guard let styleVariant else {
            completionHandler?(.failure(MTError.bridgeNotLoaded))
            return
        }

        withMapView(completionHandler) { $0.getId(for: styleVariant, completionHandler: completionHandler) }
    }

    /// Returns id for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get id.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getId(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { $0.getId(for: styleVariant, completionHandler: completionHandler) }
    }

    /// Returns name of the current reference style.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getNameForCurrentReferenceStyle(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {
        withMapView(completionHandler) { $0.getName(for: referenceStyle, completionHandler: completionHandler) }
    }

    /// Returns name of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get name.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getName(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { $0.getName(for: referenceStyle, completionHandler: completionHandler) }
    }

    /// Returns name of the current style variant, if it exists.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getNameForCurrentStyleVariant(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {
        guard let styleVariant else {
            completionHandler?(.failure(MTError.bridgeNotLoaded))
            return
        }

        withMapView(completionHandler) { $0.getName(for: styleVariant, completionHandler: completionHandler) }
    }

    /// Returns name for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get name.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getName(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { $0.getName(for: styleVariant, completionHandler: completionHandler) }
    }

    /// Returns description of the current reference style.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getDescriptionForCurrentReferenceStyle(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {
        withMapView(completionHandler) { $0.getDescription(for: referenceStyle, completionHandler: completionHandler) }
    }

    /// Returns description of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get description.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getDescription(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { $0.getDescription(for: referenceStyle, completionHandler: completionHandler) }
    }

    /// Returns description of the current style variant, if it exists.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getDescriptionForCurrentStyleVariant(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {
        guard let styleVariant else {
            completionHandler?(.failure(MTError.bridgeNotLoaded))
            return
        }

        withMapView(completionHandler) { $0.getDescription(for: styleVariant, completionHandler: completionHandler) }
    }

    /// Returns description for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get description.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getDescription(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { $0.getDescription(for: styleVariant, completionHandler: completionHandler) }
    }

    /// Returns fullname of the current reference style.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getFullNameForCurrentReferenceStyle(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {
        withMapView(completionHandler) { $0.getFullName(for: referenceStyle, completionHandler: completionHandler) }
    }

    /// Returns fullname of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get fullname.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getFullName(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { $0.getFullName(for: referenceStyle, completionHandler: completionHandler) }
    }

    /// Returns fullname of the current style variant, if it exists.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getFullNameForCurrentStyleVariant(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {
        guard let styleVariant else {
            completionHandler?(.failure(MTError.bridgeNotLoaded))
            return
        }

        withMapView(completionHandler) { $0.getFullName(for: styleVariant, completionHandler: completionHandler) }
    }

    /// Returns fullname for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get fullname.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getFullName(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { $0.getFullName(for: styleVariant, completionHandler: completionHandler) }
    }

    /// Returns imageurl of the current reference style.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getImageURLForCurrentReferenceStyle(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {
        withMapView(completionHandler) { $0.getImageURL(for: referenceStyle, completionHandler: completionHandler) }
    }

    /// Returns imageurl of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get imageurl.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getImageURL(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { $0.getImageURL(for: referenceStyle, completionHandler: completionHandler) }
    }

    /// Returns imageurl of the current style variant, if it exists.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getImageURLForCurrentStyleVariant(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {
        guard let styleVariant else {
            completionHandler?(.failure(MTError.bridgeNotLoaded))
            return
        }

        withMapView(completionHandler) { $0.getImageURL(for: styleVariant, completionHandler: completionHandler) }
    }

    /// Returns imageurl for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get imageurl.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getImageURL(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { $0.getImageURL(for: styleVariant, completionHandler: completionHandler) }
    }

    /// Returns expandedstyleurl of the current reference style.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getExpandedStyleURLForCurrentReferenceStyle(
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.getExpandedStyleURL(for: referenceStyle, completionHandler: completionHandler)
        }
    }

    /// Returns expandedstyleurl of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get expandedstyleurl.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getExpandedStyleURL(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.getExpandedStyleURL(for: referenceStyle, completionHandler: completionHandler)
        }
    }

    /// Returns expandedstyleurl of the current style variant, if it exists.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getExpandedStyleURLForCurrentStyleVariant(
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        guard let styleVariant else {
            completionHandler?(.failure(MTError.bridgeNotLoaded))
            return
        }

        withMapView(completionHandler) { mapView in
            mapView.getExpandedStyleURL(for: styleVariant, completionHandler: completionHandler)
        }
    }

    /// Returns expandedstyleurl for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get expandedstyleurl.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getExpandedStyleURL(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.getExpandedStyleURL(for: styleVariant, completionHandler: completionHandler)
        }
    }

    // MARK: - Utilities
    /// Forces a style reload using the current reference style and variant.
    /// Also reapplies any configured `space` from map options to keep background consistent.
    /// - Parameters:
    ///   - completionHandler: Optional completion handler (deprecated; prefer async overload).
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func forceReloadStyle(completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        setStyle(referenceStyle, styleVariant: styleVariant) { [weak self] result in
            // Re-apply space if configured in options.
            if let space = self?.mapView?.options?.space {
                Task { [weak self] in await self?.mapView?.setSpace(space) }
            }
            completionHandler?(result)
        }
    }

    /// Forces a style reload using the current reference style and variant.
    /// Also reapplies any configured `space` from map options to keep background consistent.
    public func forceReloadStyle() async {
        await withCheckedContinuation { continuation in
            forceReloadStyle { _ in
                continuation.resume()
            }
        }
    }
}

extension MTStyle {

    /// Returns description of the current reference style.
    public func getDescriptionForCurrentReferenceStyle() async -> String {
        await withCheckedContinuation { continuation in
            getDescriptionForCurrentReferenceStyle { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns description of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get description.
    public func getDescription(for referenceStyle: MTMapReferenceStyle) async -> String {
        await withCheckedContinuation { continuation in
            getDescription(for: referenceStyle) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns description of the current style variant, if it exists.
    public func getDescriptionForCurrentStyleVariant() async -> String? {
        await withCheckedContinuation { continuation in
            getDescriptionForCurrentStyleVariant { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns description for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get description.
    public func getDescription(for styleVariant: MTMapStyleVariant) async -> String {
        await withCheckedContinuation { continuation in
            getDescription(for: styleVariant) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns fullname of the current reference style.
    public func getFullNameForCurrentReferenceStyle() async -> String {
        await withCheckedContinuation { continuation in
            getFullNameForCurrentReferenceStyle { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns fullname of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get fullname.
    public func getFullName(for referenceStyle: MTMapReferenceStyle) async -> String {
        await withCheckedContinuation { continuation in
            getFullName(for: referenceStyle) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns fullname of the current style variant, if it exists.
    public func getFullNameForCurrentStyleVariant() async -> String? {
        await withCheckedContinuation { continuation in
            getFullNameForCurrentStyleVariant { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns fullname for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get fullname.
    public func getFullName(for styleVariant: MTMapStyleVariant) async -> String {
        await withCheckedContinuation { continuation in
            getFullName(for: styleVariant) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns imageurl of the current reference style.
    public func getImageURLForCurrentReferenceStyle() async -> String {
        await withCheckedContinuation { continuation in
            getImageURLForCurrentReferenceStyle { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns imageurl of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get imageurl.
    public func getImageURL(for referenceStyle: MTMapReferenceStyle) async -> String {
        await withCheckedContinuation { continuation in
            getImageURL(for: referenceStyle) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns imageurl of the current style variant, if it exists.
    public func getImageURLForCurrentStyleVariant() async -> String? {
        await withCheckedContinuation { continuation in
            getImageURLForCurrentStyleVariant { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns imageurl for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get imageurl.
    public func getImageURL(for styleVariant: MTMapStyleVariant) async -> String {
        await withCheckedContinuation { continuation in
            getImageURL(for: styleVariant) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns expandedstyleurl of the current reference style.
    public func getExpandedStyleURLForCurrentReferenceStyle() async -> String {
        await withCheckedContinuation { continuation in
            getExpandedStyleURLForCurrentReferenceStyle { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns expandedstyleurl of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get expandedstyleurl.
    public func getExpandedStyleURL(for referenceStyle: MTMapReferenceStyle) async -> String {
        await withCheckedContinuation { continuation in
            getExpandedStyleURL(for: referenceStyle) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns expandedstyleurl of the current style variant, if it exists.
    public func getExpandedStyleURLForCurrentStyleVariant() async -> String? {
        await withCheckedContinuation { continuation in
            getExpandedStyleURLForCurrentStyleVariant { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns expandedstyleurl for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get expandedstyleurl.
    public func getExpandedStyleURL(for styleVariant: MTMapStyleVariant) async -> String {
        await withCheckedContinuation { continuation in
            getExpandedStyleURL(for: styleVariant) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns type of the current reference style.
    public func getTypeForCurrentReferenceStyle() async -> String {
        await withCheckedContinuation { continuation in
            getTypeForCurrentReferenceStyle { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns type of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get type.
    public func getType(for referenceStyle: MTMapReferenceStyle) async -> String {
        await withCheckedContinuation { continuation in
            getType(for: referenceStyle) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns type of the current style variant, if it exists.
    public func getTypeForCurrentStyleVariant() async -> String? {
        await withCheckedContinuation { continuation in
            getTypeForCurrentStyleVariant { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns type for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get type.
    public func getType(for styleVariant: MTMapStyleVariant) async -> String {
        await withCheckedContinuation { continuation in
            getType(for: styleVariant) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }
    /// Adds a source to the map.
    ///
    /// - Parameters:
    ///     - source: Source to be added.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func addSource(_ source: MTSource, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        mapSources[source.identifier] = source

        withMapView(completionHandler) { $0.addSource(source, completionHandler: completionHandler) }
    }

    /// Removes a source from the map.
    ///
    /// - Parameters:
    ///     - source: Source to be removed.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func removeSource(_ source: MTSource, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        mapSources.removeValue(forKey: source.identifier)

        withMapView(completionHandler) { $0.removeSource(source, completionHandler: completionHandler) }
    }

    /// Returns a boolean indicating whether a source is already added to the map.
    public func sourceExists(_ source: MTSource) -> Bool {
        return sourceExists(withId: source.identifier)
    }

    /// Returns a boolean indicating whether a source with the provided ID is already added to the map.
    public func sourceExists(withId id: String) -> Bool {
        return mapSources[id] != nil
    }
}

extension MTStyle {
    /// Adds a layer to the map.
    ///
    /// - Parameters:
    ///     - layer: Layer to be added.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func addLayer(_ layer: MTLayer, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        mapLayers[layer.identifier] = layer

        // Background layers have no source; add them directly.
        if layer.type == .background {
            withMapView(completionHandler) { $0.addLayer(layer, completionHandler: completionHandler) }
        } else if sourceExists(withId: layer.sourceIdentifier) {
            guard let mapView else {
                completionHandler?(.failure(MTError.bridgeNotLoaded))
                return
            }

            mapView.isSourceLoaded(id: layer.sourceIdentifier) { [weak self] result in
                guard let self else {
                    completionHandler?(.failure(MTError.bridgeNotLoaded))
                    return
                }

                switch result {
                case .success(let isLoaded):
                    if isLoaded {
                        withMapView(completionHandler) { $0.addLayer(layer, completionHandler: completionHandler) }
                    } else {
                        let layerTask = StyleTask(name: layer.identifier) { [weak self] in
                            self?.withMapView(completionHandler) { mapView in
                                mapView.addLayer(layer, completionHandler: completionHandler)
                            }
                        }

                        queue.append(layerTask)
                    }
                case .failure(let error):
                    mapLayers[layer.identifier] = nil

                    // isSourceLoaded returns undefined when the source is missing on the JS side.
                    if case .unsupportedReturnType = error {
                        completionHandler?(.failure(MTError.missingParent))
                    } else {
                        completionHandler?(.failure(error))
                    }
                }
            }
        } else {
            completionHandler?(.failure(MTError.missingParent))
        }
    }

    /// Adds multiple layers to the map.
    ///
    /// - Parameters:
    ///     - layers: Layers to be added.
    /// - Note: All parent sources must be loaded prior to calling this method.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func addLayers(_ layers: [MTLayer], completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        for layer in layers {
            mapLayers[layer.identifier] = layer
        }

        withMapView(completionHandler) { $0.addLayers(layers, completionHandler: completionHandler) }
    }

    /// Removes a layer from the map.
    ///
    /// - Parameters:
    ///     - layer: Layer to be removed.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func removeLayer(_ layer: MTLayer, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        mapLayers.removeValue(forKey: layer.identifier)

        withMapView(completionHandler) { $0.removeLayer(layer, completionHandler: completionHandler) }
    }

    /// Remove multiple layers from the map.
    ///
    /// - Parameters:
    ///     - layers: Layers to be removed.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func removeLayers(_ layers: [MTLayer], completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        for layer in layers {
            mapLayers.removeValue(forKey: layer.identifier)
        }

        withMapView(completionHandler) { $0.removeLayers(layers, completionHandler: completionHandler) }
    }

    /// Moves a layer to a different z-position.
    ///
    /// - Parameters:
    ///   - id: The ID of the layer to move.
    ///   - beforeId: The ID of an existing layer to insert the new layer before, resulting in the new layer appearing
    ///               visually beneath the `beforeId` layer. If `nil`, the layer is appended to the end of the layers
    ///               array and appears visually above all other layers.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func moveLayer(
        id: String,
        beforeId: String? = nil,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.moveLayer(id: id, beforeId: beforeId, completionHandler: completionHandler)
        }
    }

    /// Returns a boolean indicating whether a layer is already added to the map.
    public func layerExists(_ layer: MTLayer) -> Bool {
        return layerExists(withId: layer.identifier)
    }

    /// Returns a boolean indicating whether a layer with the provided ID is already added to the map.
    public func layerExists(withId id: String) -> Bool {
        return mapLayers[id] != nil
    }
}

// Concurrency
extension MTStyle {
    /// Updates the map's style object with a new value.
    ///
    /// Setting the style resets custom sources and layers, so make sure to wait for style to load
    /// (``MTEvent/styleDidUpdate``) before adding them.
    ///   - Parameters:
    ///     - referenceStyle:  Desired reference map style.
    ///     - styleVariant: Optional variant of the reference style.
    public func setStyle(_ referenceStyle: MTMapReferenceStyle, styleVariant: MTMapStyleVariant?) async {
        await withCheckedContinuation { continuation in
            setStyle(referenceStyle, styleVariant: styleVariant) { _ in
                continuation.resume()
            }
        }
    }

    /// Returns ID of the current reference style.
    public func getIdForCurrentReferenceStyle() async -> String {
        await withCheckedContinuation { continuation in
            getIdForCurrentReferenceStyle { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns ID for the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get id.
    public func getId(for referenceStyle: MTMapReferenceStyle) async -> String {
        await withCheckedContinuation { continuation in
            getId(for: referenceStyle) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns ID of the current style variant, if it exists.
    public func getIdForCurrentStyleVariant() async -> String? {
        await withCheckedContinuation { continuation in
            getIdForCurrentStyleVariant { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns id for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get id.
    public func getId(for styleVariant: MTMapStyleVariant) async -> String {
        await withCheckedContinuation { continuation in
            getId(for: styleVariant) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns name of the current reference style.
    public func getNameForCurrentReferenceStyle() async -> String {
        await withCheckedContinuation { continuation in
            getNameForCurrentReferenceStyle { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns name of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get name.
    public func getName(for referenceStyle: MTMapReferenceStyle) async -> String {
        await withCheckedContinuation { continuation in
            getName(for: referenceStyle) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns name of the current style variant, if it exists.
    public func getNameForCurrentStyleVariant() async -> String? {
        await withCheckedContinuation { continuation in
            getNameForCurrentStyleVariant { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Returns name for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get name.
    public func getName(for styleVariant: MTMapStyleVariant) async -> String {
        await withCheckedContinuation { continuation in
            getName(for: styleVariant) { result in
                switch result {
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }
            }
        }
    }

    /// Adds a source to the map.
    ///
    /// - Parameters:
    ///     - source: Source to be added.
    /// - Throws: A ``MTStyleError.sourceAlreadyExists`` if source with the same
    /// id is already added to the map.
    public func addSource(_ source: MTSource) async throws {
        if mapSources[source.identifier] != nil {
            throw MTStyleError.sourceAlreadyExists
        }

        try await withCheckedThrowingContinuation { continuation in
            addSource(source) { result in
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    /// Removes a source from the map.
    ///
    /// - Parameters:
    ///     - source: Source to be removed.
    /// - Throws: A ``MTStyleError.sourceNotFound`` if source does not exist on the map.
    public func removeSource(_ source: MTSource) async throws {
        try await withCheckedThrowingContinuation { continuation in
            removeSource(source) { result in
                switch result {
                case .success:
                    switch result {
                case .success(let res):
                    continuation.resume(returning: res)
                case .failure(let err):
                    continuation.resume(throwing: err)
                }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    /// Adds a layer to the map.
    ///
    /// - Parameters:
    ///     - layer: Layer to be added.
    /// - Throws: A ``MTStyleError.layerAlreadyExists`` if layer with the same
    /// id is already added to the map.
    public func addLayer(_ layer: MTLayer) async throws {
        guard mapLayers[layer.identifier] == nil else {
            throw MTStyleError.layerAlreadyExists
        }

        try await withCheckedThrowingContinuation { continuation in
            addLayer(layer) { result in
                switch result {
                case .success:
                    switch result {
                case .success(let res):
                    continuation.resume(returning: res)
                case .failure(let err):
                    continuation.resume(throwing: err)
                }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    /// Adds multiple layers to the map.
    ///
    /// - Parameters:
    ///     - layers: Layers to be added.
    /// - Note: All parent sources must be loaded prior to calling this method.
    public func addLayers(_ layers: [MTLayer]) async throws {
        try await withCheckedThrowingContinuation { continuation in
            addLayers(layers) { result in
                switch result {
                case .success:
                    switch result {
                case .success(let res):
                    continuation.resume(returning: res)
                case .failure(let err):
                    continuation.resume(throwing: err)
                }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    /// Removes a layer from the map.
    ///
    /// - Parameters:
    ///     - layer: Layer to be removed.
    /// - Throws: A ``MTStyleError.layerNotFound`` if layer does not exist on the map.
    public func removeLayer(_ layer: MTLayer) async throws {
        try await withCheckedThrowingContinuation { continuation in
            removeLayer(layer) { result in
                switch result {
                case .success:
                    switch result {
                case .success(let res):
                    continuation.resume(returning: res)
                case .failure(let err):
                    continuation.resume(throwing: err)
                }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    /// Removes multiple layers from the map.
    ///
    /// - Parameters:
    ///     - layers: Layers to be removed.
    public func removeLayers(_ layers: [MTLayer]) async throws {
        try await withCheckedThrowingContinuation { continuation in
            removeLayers(layers) { result in
                switch result {
                case .success:
                    switch result {
                case .success(let res):
                    continuation.resume(returning: res)
                case .failure(let err):
                    continuation.resume(throwing: err)
                }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    /// Moves a layer to a different z-position.
    ///
    /// - Parameters:
    ///   - id: The ID of the layer to move.
    ///   - beforeId: The ID of an existing layer to insert the new layer before, resulting in the new layer appearing
    ///               visually beneath the `beforeId` layer. If `nil`, the layer is appended to the end of the layers
    ///               array and appears visually above all other layers.
    public func moveLayer(id: String, beforeId: String? = nil) async throws {
        try await withCheckedThrowingContinuation { continuation in
            moveLayer(id: id, beforeId: beforeId) { result in
                switch result {
                case .success:
                    switch result {
                case .success(let res):
                    continuation.resume(returning: res)
                case .failure(let err):
                    continuation.resume(throwing: err)
                }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

// MARK: - Style property setters
extension MTStyle {
    /// Sets min/max zoom levels at which a layer is rendered.
    /// - Parameters:
    ///   - layerId: Target layer identifier.
    ///   - minzoom: The minimum zoom level.
    ///   - maxzoom: The maximum zoom level.
    ///   - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setLayerZoomRange(
        layerId: String,
        minzoom: Double,
        maxzoom: Double,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.setLayerZoomRange(
                forLayerId: layerId,
                minzoom: minzoom,
                maxzoom: maxzoom,
                completionHandler: completionHandler
            )
        }
    }

    /// Sets a filter expression on a layer.
    /// - Parameters:
    ///   - layerId: Target layer identifier.
    ///   - filter: Expression value
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setFilter(
        layerId: String,
        filter: MTPropertyValue,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.setFilter(forLayerId: layerId, filter: filter, completionHandler: completionHandler)
        }
    }

    /// Sets a layout property on a layer.
    /// - Parameters:
    ///   - layerId: Target layer identifier.
    ///   - name: Layout property name
    ///   - value: Property value or expression.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setLayoutProperty(
        layerId: String,
        name: String,
        value: MTPropertyValue,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.setLayoutProperty(
                forLayerId: layerId,
                name: name,
                value: value,
                completionHandler: completionHandler
            )
        }
    }

    /// Sets a paint property on a layer.
    /// - Parameters:
    ///   - layerId: Target layer identifier.
    ///   - name: Paint property name
    ///   - value: Property value or expression.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setPaintProperty(
        layerId: String,
        name: String,
        value: MTPropertyValue,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.setPaintProperty(
                forLayerId: layerId,
                name: name,
                value: value,
                completionHandler: completionHandler
            )
        }
    }

    // MARK: - Typed property setters (overloads)
    /// Sets a symbol layout property using a typed key.
    /// - Parameters:
    ///   - layerId: Target layer identifier.
    ///   - property: Typed layout property key for symbol layers.
    ///   - value: Property value or expression.
    ///   - completionHandler: A handler block to execute when function finishes.
    public func setLayoutProperty(
        layerId: String,
        property: MTSymbolLayoutProperty,
        value: MTPropertyValue,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.setLayoutProperty(
                forLayerId: layerId,
                property: property,
                value: value,
                completionHandler: completionHandler
            )
        }
    }

    /// Sets a circle paint property using a typed key.
    /// - Parameters:
    ///   - layerId: Target layer identifier.
    ///   - property: Typed paint property key for circle layers.
    ///   - value: Property value or expression.
    ///   - completionHandler: A handler block to execute when function finishes.
    public func setPaintProperty(
        layerId: String,
        property: MTCirclePaintProperty,
        value: MTPropertyValue,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.setPaintProperty(
                forLayerId: layerId,
                property: property,
                value: value,
                completionHandler: completionHandler
            )
        }
    }

    /// Sets a symbol paint property using a typed key.
    /// - Parameters:
    ///   - layerId: Target layer identifier.
    ///   - property: Typed paint property key for symbol layers.
    ///   - value: Property value or expression.
    ///   - completionHandler: A handler block to execute when function finishes.
    public func setPaintProperty(
        layerId: String,
        property: MTSymbolPaintProperty,
        value: MTPropertyValue,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.setPaintProperty(
                forLayerId: layerId,
                property: property,
                value: value,
                completionHandler: completionHandler
            )
        }
    }
}

// Concurrency: style property setters
extension MTStyle {
    /// Sets min/max zoom levels at which a layer is rendered.
    /// - Parameters:
    ///   - layerId: Target layer identifier.
    ///   - minzoom: The minimum zoom level.
    ///   - maxzoom: The maximum zoom level.
    public func setLayerZoomRange(layerId: String, minzoom: Double, maxzoom: Double) async {
        await withCheckedContinuation { continuation in
            setLayerZoomRange(layerId: layerId, minzoom: minzoom, maxzoom: maxzoom) { _ in
                continuation.resume()
            }
        }
    }

    public func setFilter(layerId: String, filter: MTPropertyValue) async {
        await withCheckedContinuation { continuation in
            setFilter(layerId: layerId, filter: filter) { _ in
                continuation.resume()
            }
        }
    }

    public func setLayoutProperty(layerId: String, name: String, value: MTPropertyValue) async {
        await withCheckedContinuation { continuation in
            setLayoutProperty(layerId: layerId, name: name, value: value) { _ in
                continuation.resume()
            }
        }
    }

    public func setPaintProperty(layerId: String, name: String, value: MTPropertyValue) async {
        await withCheckedContinuation { continuation in
            setPaintProperty(layerId: layerId, name: name, value: value) { _ in
                continuation.resume()
            }
        }
    }

    // MARK: - Typed property setters (async)
    /// Sets a symbol layout property using a typed key (async).
    /// - Parameters:
    ///   - layerId: Target layer identifier.
    ///   - property: Typed layout property key for symbol layers.
    ///   - value: Property value or expression.
    public func setLayoutProperty(layerId: String, property: MTSymbolLayoutProperty, value: MTPropertyValue) async {
        await setLayoutProperty(layerId: layerId, name: property.rawValue, value: value)
    }

    /// Sets a circle paint property using a typed key (async).
    /// - Parameters:
    ///   - layerId: Target layer identifier.
    ///   - property: Typed paint property key for circle layers.
    ///   - value: Property value or expression.
    public func setPaintProperty(layerId: String, property: MTCirclePaintProperty, value: MTPropertyValue) async {
        await setPaintProperty(layerId: layerId, name: property.rawValue, value: value)
    }

    /// Sets a symbol paint property using a typed key (async).
    /// - Parameters:
    ///   - layerId: Target layer identifier.
    ///   - property: Typed paint property key for symbol layers.
    ///   - value: Property value or expression.
    public func setPaintProperty(layerId: String, property: MTSymbolPaintProperty, value: MTPropertyValue) async {
        await setPaintProperty(layerId: layerId, name: property.rawValue, value: value)
    }
}

// MARK: - Helpers: Point layer
extension MTStyle {
    // Adds a point visualization layer using the helper with the provided options.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    internal func addPointLayer(
        _ options: MTPointLayerOptions,
        completionHandler: ((Result<MTPointLayerResult, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            let command = AddPointLayer(options: options, colorRampIdentifier: nil)
            mapView.runCommandWithStringReturnValue(command) { result in
                switch result {
                case .success(let jsonString):
                    do {
                        let data = Data(jsonString.utf8)
                        let decodedResult = try JSONDecoder().decode(MTPointLayerResult.self, from: data)
                        completionHandler?(.success(decodedResult))
                    } catch {
                        completionHandler?(.failure(
                            MTError.invalidResultType(description: "Failed to decode JSON result.")
                        ))
                    }
                case .failure(let error):
                    completionHandler?(.failure(error))
                }
            }
        }
    }
}

extension MTStyle {
    // Adds a point visualization layer using the helper with the provided options (async).
    internal func addPointLayer(_ options: MTPointLayerOptions) async throws -> MTPointLayerResult {
        return try await withCheckedThrowingContinuation { continuation in
            addPointLayer(options) { res in
                switch res {
                case .success(let r):
                    continuation.resume(returning: r)
                case .failure(let err):
                    continuation.resume(throwing: err)
                }
            }
        }
    }
}

// MARK: - Helpers: Point layer with ColorRamp
extension MTStyle {
    // Deprecated completion-based variant that sets a ColorRamp as pointColor
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    internal func addPointLayer(
        _ options: MTPointLayerOptions,
        colorRamp: MTColorRamp,
        in mapView: MTMapView,
        completionHandler: ((Result<MTPointLayerResult, MTError>) -> Void)? = nil
    ) {
        Task { @MainActor in
            _ = try? await colorRamp.getBounds(in: mapView) // ensure ramp is initialized
            mapView.runCommandWithStringReturnValue(
                AddPointLayer(
                    options: options,
                    colorRampIdentifier: colorRamp.identifier
                )
            ) { result in
                switch result {
                case .success(let jsonString):
                    do {
                        let data = Data(jsonString.utf8)
                        let decodedResult = try JSONDecoder().decode(MTPointLayerResult.self, from: data)
                        completionHandler?(.success(decodedResult))
                    } catch {
                        completionHandler?(.failure(
                        MTError.invalidResultType(description: "Failed to decode JSON result.")
                    ))
                    }
                case .failure(let error):
                    completionHandler?(.failure(error))
                }
            }
        }
    }

    // Async variant that sets a ColorRamp as pointColor
    internal func addPointLayer(
        _ options: MTPointLayerOptions,
        colorRamp: MTColorRamp,
        in mapView: MTMapView
    ) async throws -> MTPointLayerResult {
        _ = try? await colorRamp.getBounds(in: mapView) // ensure ramp is initialized
        return try await withCheckedThrowingContinuation { continuation in
            self.addPointLayer(options, colorRamp: colorRamp, in: mapView) { res in
                switch res {
                case .success(let r):
                    continuation.resume(returning: r)
                case .failure(let err):
                    continuation.resume(throwing: err)
                }
            }
        }
    }
}

// MARK: - Helpers: Heatmap layer
extension MTStyle {
    // Deprecated completion-based variant
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    internal func addHeatmapLayer(
        _ options: MTHeatmapLayerOptions,
        colorRamp: MTColorRamp? = nil,
        in mapView: MTMapView,
        completionHandler: ((Result<MTHeatmapLayerResult, MTError>) -> Void)? = nil
    ) {
        Task { @MainActor in
            if let colorRamp {
                _ = try? await colorRamp.getBounds(in: mapView)
                mapView.runCommandWithStringReturnValue(
                    AddHeatmapLayer(
                        options: options,
                        colorRampIdentifier: colorRamp.identifier
                    )
                ) { result in
                    switch result {
                    case .success(let jsonString):
                        do {
                            let data = Data(jsonString.utf8)
                            let decodedResult = try JSONDecoder().decode(MTHeatmapLayerResult.self, from: data)
                            completionHandler?(.success(decodedResult))
                        } catch {
                            completionHandler?(.failure(
                        MTError.invalidResultType(description: "Failed to decode JSON result.")
                    ))
                        }
                    case .failure(let error):
                        completionHandler?(.failure(error))
                    }
                }
            } else {
                mapView.runCommandWithStringReturnValue(
                    AddHeatmapLayer(
                        options: options,
                        colorRampIdentifier: nil
                    )
                ) { result in
                    switch result {
                    case .success(let jsonString):
                        do {
                            let data = Data(jsonString.utf8)
                            let decodedResult = try JSONDecoder().decode(MTHeatmapLayerResult.self, from: data)
                            completionHandler?(.success(decodedResult))
                        } catch {
                            completionHandler?(.failure(
                        MTError.invalidResultType(description: "Failed to decode JSON result.")
                    ))
                        }
                    case .failure(let error):
                        completionHandler?(.failure(error))
                    }
                }
            }
        }
    }

    // Async variant
    internal func addHeatmapLayer(
        _ options: MTHeatmapLayerOptions,
        colorRamp: MTColorRamp? = nil,
        in mapView: MTMapView
    ) async throws -> MTHeatmapLayerResult {
        if let colorRamp {
            _ = try? await colorRamp.getBounds(in: mapView)
        }

        return try await withCheckedThrowingContinuation { continuation in
            self.addHeatmapLayer(options, colorRamp: colorRamp, in: mapView) { res in
                switch res {
                case .success(let res):
                    continuation.resume(returning: res)
                case .failure(let err):
                    continuation.resume(throwing: err)
                }
            }
        }
    }
}

// MARK: - Helpers: Polyline (Line) layer
extension MTStyle {
    // Deprecated completion-based variant
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    internal func addPolylineLayer(
        _ options: MTPolylineLayerOptions,
        completionHandler: ((Result<MTPolylineLayerResult, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.runCommandWithStringReturnValue(AddPolylineLayer(options: options)) { result in
                switch result {
                case .success(let jsonString):
                    do {
                        let data = Data(jsonString.utf8)
                        let decodedResult = try JSONDecoder().decode(MTPolylineLayerResult.self, from: data)
                        completionHandler?(.success(decodedResult))
                    } catch {
                        completionHandler?(.failure(
                            MTError.invalidResultType(description: "Failed to decode JSON result.")
                        ))
                    }
                case .failure(let error):
                    completionHandler?(.failure(error))
                }
            }
        }
    }
}

extension MTStyle {
    // Async variant
    internal func addPolylineLayer(_ options: MTPolylineLayerOptions) async throws -> MTPolylineLayerResult {
        return try await withCheckedThrowingContinuation { continuation in
            addPolylineLayer(options) { res in
                switch res {
                case .success(let res):
                    continuation.resume(returning: res)
                case .failure(let err):
                    continuation.resume(throwing: err)
                }
            }
        }
    }
}

// MARK: - Helpers: Polygon (Fill) layer
extension MTStyle {
    // Deprecated completion-based variant
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    internal func addPolygonLayer(
        _ options: MTPolygonLayerOptions,
        completionHandler: ((Result<MTPolygonLayerResult, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { mapView in
            mapView.runCommandWithStringReturnValue(AddPolygonLayer(options: options)) { result in
                switch result {
                case .success(let jsonString):
                    do {
                        let data = Data(jsonString.utf8)
                        let decodedResult = try JSONDecoder().decode(MTPolygonLayerResult.self, from: data)
                        completionHandler?(.success(decodedResult))
                    } catch {
                        completionHandler?(.failure(
                            MTError.invalidResultType(description: "Failed to decode JSON result.")
                        ))
                    }
                case .failure(let error):
                    completionHandler?(.failure(error))
                }
            }
        }
    }
}

extension MTStyle {
    // Async variant
    internal func addPolygonLayer(_ options: MTPolygonLayerOptions) async throws -> MTPolygonLayerResult {
        return try await withCheckedThrowingContinuation { continuation in
            addPolygonLayer(options) { res in
                switch res {
                case .success(let res):
                    continuation.resume(returning: res)
                case .failure(let err):
                    continuation.resume(throwing: err)
                }
            }
        }
    }
}

extension MTStyle {
    /// Returns type of the current reference style.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getTypeForCurrentReferenceStyle(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {
        withMapView(completionHandler) { $0.getType(for: referenceStyle, completionHandler: completionHandler) }
    }

    /// Returns type of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get type.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getType(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { $0.getType(for: referenceStyle, completionHandler: completionHandler) }
    }

    /// Returns type of the current style variant, if it exists.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getTypeForCurrentStyleVariant(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {
        guard let styleVariant else {
            completionHandler?(.failure(MTError.bridgeNotLoaded))
            return
        }

        withMapView(completionHandler) { $0.getType(for: styleVariant, completionHandler: completionHandler) }
    }

    /// Returns type for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get type.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getType(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {
        withMapView(completionHandler) { $0.getType(for: styleVariant, completionHandler: completionHandler) }
    }
}

// MARK: - Map view access
extension MTStyle {
    // The style can outlive its map view, e.g. while app code or an unfinished Task still
    // references it. Calls made after that fail with bridgeNotLoaded instead of crashing.
    internal func withMapView<T>(
        _ completionHandler: ((Result<T, MTError>) -> Void)?,
        _ body: (MTMapView) -> Void
    ) {
        guard let mapView else {
            completionHandler?(.failure(MTError.bridgeNotLoaded))
            return
        }

        body(mapView)
    }

    internal func requireMapView() throws -> MTMapView {
        guard let mapView else {
            throw MTError.bridgeNotLoaded
        }

        return mapView
    }
}
