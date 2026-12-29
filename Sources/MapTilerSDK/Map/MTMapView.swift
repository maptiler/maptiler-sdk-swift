//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTMapView.swift
//  MapTilerSDK
//

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif
import WebKit
import CoreLocation

package class MTWeakContentDelegate {
    var id: String
    weak var delegate: (any MTMapViewContentDelegate)?

    init(delegate: MTMapViewContentDelegate? = nil) {
        self.id = UUID().uuidString
        self.delegate = delegate
    }
}

/// Delegate responsible for map event propagation
@MainActor
public protocol MTMapViewDelegate: AnyObject {
    /// Triggers when map is fully initialized.
    func mapViewDidInitialize(_ mapView: MTMapView)

    /// Triggers when event ocurrs.
    func mapView(_ mapView: MTMapView, didTriggerEvent event: MTEvent, with data: MTData?)

    /// Triggers when location is updated.
    func mapView(_ mapView: MTMapView, didUpdateLocation location: CLLocation)
}

@MainActor
package protocol MTMapViewContentDelegate: AnyObject {
    func mapView(_ mapView: MTMapView, didTriggerEvent event: MTEvent, with data: MTData?)
}

extension MTMapViewDelegate {
    public func mapView(_ mapView: MTMapView, didUpdateLocation location: CLLocation) {
        MTLogger.log("MTLocationManager didUpdateLocation", type: .info)
    }
}

/// Object representing the map on the screen.
///
/// Exposes methods and properties that enable changes to the map,
/// and fires events that can be interacted with.
open class MTMapView: UIView, Sendable {
    /// Proxy style object of the map.
    public private(set) var style: MTStyle?

    /// Storage for the location manager owned by the MapTilerSDKLocation module.
    ///
    /// Typed as AnyObject so the core module has no reference to CLLocationManager APIs.
    package var locationManagerStorage: AnyObject?

    private var referenceStyleProxy: MTMapReferenceStyle = .streets
    private var styleVariantProxy: MTMapStyleVariant?
    private var initializedReferenceStyle: MTMapReferenceStyle?
    private var initializedStyleVariant: MTMapStyleVariant?

    /// Current options of the map object.
    public var options: MTMapOptions? = MTMapOptions()

    /// Service responsible for gestures handling
    public var gestureService: MTGestureService?

    /// Delegate object responsible for event propagation
    public weak var delegate: MTMapViewDelegate?

    package var contentDelegates: [String: MTWeakContentDelegate] = [:]

    private var modules: [String: MTMapModule] = [:]

    /// Boolean indicating whether map is initialized,
    public private(set) var isInitialized: Bool = false

    /// Triggers when map initializes for the first time.
    public var didInitialize: (() -> Void)?

    package var bridge: MTBridge?

    package var eventProcessor: EventProcessor?

    private var webViewExecutor: WebViewExecutor?

    // Web content process terminations since the map was last ready, used to stop reloading in a crash loop.
    private var webContentProcessTerminationCount = 0
    private static let maxWebContentProcessRecoveries = 3

    /// Initializes the map with the frame.
    override public init(frame: CGRect) {
        super.init(frame: frame)

        commonInit()
    }

    /// Initializes the map with the coder.
    required public init?(coder: NSCoder) {
        super.init(coder: coder)

        commonInit()
    }

    /// Initializes the map with the frame, options and style.
    convenience public init(
        frame: CGRect,
        options: MTMapOptions,
        referenceStyle: MTMapReferenceStyle,
        styleVariant: MTMapStyleVariant? = nil
    ) {
        self.init(frame: frame)

        self.options = options

        self.referenceStyleProxy = referenceStyle
        self.styleVariantProxy = styleVariant
    }

    /// Initializes the map with the options.
    convenience public init(options: MTMapOptions?) {
        self.init()

        self.options = options
    }

    // MTMapView, like any UIView, must be released on the main thread; destroy() tears down the
    // WKWebView, which WebKit does not support off the main thread. assumeIsolated makes a release
    // on another thread fail here, at a clear location. An isolated deinit is not used because
    // MTMapView is open: it would break subclasses that declare a deinit.
    deinit {
        MainActor.assumeIsolated {
            destroy()
        }
    }

    /// Destroys the map view and its underlying bridging pipeline.
    ///
    /// Call this when the map view is being permanently removed from the view hierarchy
    public func destroy() {
        // Must not go through runCommand: destroy() runs from deinit, and a Task capturing
        // self would outlive the instance. The executor is also torn down below, so the
        // command has to be dispatched synchronously before cleanUp().
        if isInitialized {
            webViewExecutor?.executeDetached(RemoveMap())
        }

        self.delegate = nil
        self.didInitialize = nil
        self.contentDelegates.removeAll()
        self.modules.removeAll()

        self.style = nil

        webViewExecutor?.cleanUp()
        webViewExecutor?.delegate = nil
        webViewExecutor = nil

        bridge?.executor = nil
        bridge = nil

        eventProcessor?.delegate = nil
        eventProcessor = nil

        gestureService = nil
    }

    private func commonInit() {
        let eventProcessor = EventProcessor()
        self.eventProcessor = eventProcessor
        eventProcessor.delegate = self

        let webViewExecutor = WebViewExecutor(frame: frame, eventProcessor: eventProcessor)
        self.webViewExecutor = webViewExecutor
        webViewExecutor.delegate = self

        if let webView = webViewExecutor.getWebView() {
            addSubview(webView)
        }

        let bridge = MTBridge(executor: webViewExecutor)
        self.bridge = bridge
        gestureService = MTGestureService(bridge: bridge, eventProcessor: eventProcessor, mapView: self)
    }

    open override func layoutSubviews() {
        super.layoutSubviews()

        if let webView = webViewExecutor?.getWebView() {
            webView.frame = bounds
        }
    }
}

extension MTMapView {
    /// Dynamically updates the request transform rules on the map.
    /// - Parameters:
    ///   - rules: A declarative set of rules for transforming network requests.
    ///   - completion: Optional completion handler with `Result<Void, MTError>`.
    public func setTransformRequest(
        _ rules: [MTRequestTransformRule]?,
        completion: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        options?.setTransformRequest(rules)
        runCommand(SetTransformRequest(rules: rules), completion: completion)
    }

    /// Reloads the map view.
    public func reload() {
        if let webView = webViewExecutor?.getWebView() {
            webView.reload()
        }
    }

    // Reloads the map after its web content process was terminated. The map is initialized again
    // from the current options and style, and `mapViewDidInitialize` fires once it is ready,
    // so content added on initialization is added again.
    package func recoverFromWebContentProcessTermination() {
        isInitialized = false
        webContentProcessTerminationCount += 1

        guard webContentProcessTerminationCount <= Self.maxWebContentProcessRecoveries else {
            MTLogger.log(
                "Map web content process terminated repeatedly, not reloading. Call reload() to try again.",
                type: .criticalError
            )

            return
        }

        MTLogger.log("Map web content process terminated, reloading the map.", type: .error)
        reload()
    }
}

extension MTMapView {

    /// Loads an offline pack onto the map view.
    ///
    /// - Note: Loading an offline pack changes the map's style to the local offline style.
    /// This process resets all custom sources, layers, and annotations.
    /// You must re-add any custom map content after the style finishes loading.
    ///
    /// When `limitToRegion` is `true` (the default), the map's camera is locked to the bounding box
    /// of the downloaded area. This physically restricts how far out the user can zoom. For example,
    /// if you downloaded a 5-mile area with a `minZoom` of 0, you will *not* be able to zoom out to 0,
    /// because the 5-mile area would become a tiny dot on the screen. The apparent minimum zoom
    /// becomes whatever level is required to fit the downloaded bounding box perfectly onto the device screen.
    ///
    /// - Parameters:
    ///   - pack: The `MTOfflinePack` to load.
    ///   - limitToRegion: Default `true` limits max bounds and zoom range to the pack's region.
    @MainActor
    public func loadOfflinePack(_ pack: MTOfflinePack, limitToRegion: Bool = true) async throws {
        let packState = await pack.state
        guard packState == .completed else {
            throw MTError.unknown(
                description: "Offline pack \(pack.id) is not ready to load. Current state: \(packState.rawValue)."
            )
        }

        let localStyleFileURL = MTOfflineStoragePaths.styleURL(for: pack.id)
        guard MTOfflineStorage.isFileVerified(at: localStyleFileURL) else {
            throw MTError.unknown(
                description: "Offline pack \(pack.id) is missing style.json on disk."
            )
        }

        let server = MTOfflineHTTPServer.shared
        if !server.isRunning {
            try await server.start()
        }

        guard server.isRunning else {
            throw MTError.offlineServerFailed
        }

        let baseURL = server.baseURLString()
        // Ensure there are no double slashes if baseURL ends with /
        let cleanBaseURL = baseURL.hasSuffix("/") ? String(baseURL.dropLast()) : baseURL
        let localStyleURLString = "\(cleanBaseURL)/offline/\(pack.id)/style.json"

        guard let url = URL(string: localStyleURLString) else { return }

        // Update the proxy so that if 'didLoad' fires after this, it uses the offline style
        // instead of reverting to the initial (online) style.
        self.setProxy(referenceStyle: .custom(url), styleVariant: nil)

        if self.style == nil {
            self.style = MTStyle(for: self, with: .custom(url), and: nil)
        }

        await self.style?.setStyle(.custom(url), styleVariant: nil)

        if limitToRegion {
            let isFlexible = {
                if case .boundingBox = pack.region.geometry { return false }
                return true
            }()
            let paddingMeters = pack.region.padding ?? (isFlexible ? 2000.0 : nil)

            let paddedBbox: MTBoundingBox
            if let pad = paddingMeters, pad > 0, isFlexible {
                // Pad flexible geometries so the camera can move around the corridor
                paddedBbox = pack.region.bbox.expanded(byMeters: pad)
            } else {
                paddedBbox = pack.region.bbox
            }
            try await self.setMaxBounds(paddedBbox.bounds)
            try await self.setMinZoom(Double(pack.region.minZoom))
            try await self.setMaxZoom(Double(pack.region.maxZoom))
        }

        // Nudge camera to force fresh tile requests and avoid visual mixing,
        // especially required when switching styles while completely offline.
        try? await Task.sleep(nanoseconds: 150_000_000)
        await self.panBy(MTPoint(x: 1, y: 1))
        await self.panBy(MTPoint(x: -1, y: -1))
    }

    /// Unloads the current offline pack and restores the map to an online style.
    /// - Parameters:
    ///   - fallbackStyle: The reference style to load after unloading the pack. Defaults to `.streets`.
    ///   - fallbackVariant: The style variant to load. Defaults to `nil`.
    ///   - resetCameraLimits: If `true` (default), clears any zoom and bounding box restrictions set by the pack.
    @MainActor
    public func unloadOfflinePack(
        fallbackStyle: MTMapReferenceStyle = .streets,
        fallbackVariant: MTMapStyleVariant? = nil,
        resetCameraLimits: Bool = true
    ) async {
        // Update the proxy and set the new online style
        self.setProxy(referenceStyle: fallbackStyle, styleVariant: fallbackVariant)
        await self.style?.setStyle(fallbackStyle, styleVariant: fallbackVariant)

        // Reset camera limits if requested
        if resetCameraLimits {
            try? await self.setMinZoom(nil)
            try? await self.setMaxZoom(nil)
            try? await self.setMaxBounds(nil)
        }

        // Nudge camera to force fresh tile requests and avoid visual mixing.
        try? await Task.sleep(nanoseconds: 150_000_000)
        await self.panBy(MTPoint(x: 1, y: 1))
        await self.panBy(MTPoint(x: -1, y: -1))
    }

    /// Creates an offline region definition using the map's current reference style and variant.
    /// - Parameters:
    ///   - bbox: The bounding box of the region.
    /// Creates an offline region definition for the current map configuration.
    ///
    /// - Parameters:
    ///   - bbox: The bounding box to download.
    ///   - minZoom: The minimum zoom level.
    ///   - maxZoom: The maximum zoom level.
    ///   - pixelRatio: The pixel ratio (defaults to 1.0).
    /// - Returns: A region definition configured with the current map's style configuration.
    @MainActor
    public func createOfflineRegion(
        bbox: MTBoundingBox,
        minZoom: Int,
        maxZoom: Int,
        pixelRatio: Float = 1.0
    ) -> MTOfflineRegionDefinition {
        createOfflineRegion(
            geometry: .boundingBox(bbox),
            minZoom: minZoom,
            maxZoom: maxZoom,
            pixelRatio: pixelRatio
        )
    }

    /// Creates an offline region definition for the current map configuration.
    ///
    /// - Parameters:
    ///   - geometry: The geometry to download (e.g. bounding box or route).
    ///   - minZoom: The minimum zoom level.
    ///   - maxZoom: The maximum zoom level.
    ///   - pixelRatio: The pixel ratio (defaults to 1.0).
    /// - Returns: A region definition configured with the current map's style configuration.
    @MainActor
    public func createOfflineRegion(
        geometry: MTOfflineRegionGeometry,
        minZoom: Int,
        maxZoom: Int,
        pixelRatio: Float = 1.0
    ) -> MTOfflineRegionDefinition {
        let currentRefStyle = style?.referenceStyle ?? referenceStyleProxy
        let currentVariant = style?.styleVariant ?? styleVariantProxy

        return MTOfflineRegionDefinition(
            geometry: geometry,
            minZoom: minZoom,
            maxZoom: maxZoom,
            referenceStyle: currentRefStyle,
            styleVariant: currentVariant,
            pixelRatio: pixelRatio
        )
    }

    /// Returns an array of GeoJSON Feature objects representing visible features at a given point.
    ///
    /// - Parameters:
    ///   - point: The point at which to query for features.
    ///   - layers: Optional list of layer IDs to filter the query.
    ///   - filter: Optional filter to apply to the query (MapLibre filter expression as JSON string).
    /// - Returns: A JSON string representing the array of features.
    public func queryRenderedFeatures(
        at point: CGPoint,
        layers: [String]? = nil,
        filter: String? = nil
    ) async throws -> String? {
        guard let webViewExecutor = webViewExecutor else {
            throw MTError.bridgeNotLoaded
        }

        let returnTypeValue = try await webViewExecutor.execute(
            QueryRenderedFeatures(point: point, layers: layers, filter: filter)
        )

        switch returnTypeValue {
        case .string(let value):
            return value
        default:
            return nil
        }
    }

    /// Returns an array of GeoJSON Feature objects representing visible features at a given point.
    ///
    /// - Parameters:
    ///   - point: The point at which to query for features.
    ///   - layers: Optional list of layer IDs to filter the query.
    ///   - filter: Optional filter to apply to the query (MapLibre filter expression as JSON string).
    ///   - completion: A completion block with the JSON string representing the array of features, or an error.
    public func queryRenderedFeatures(
        at point: CGPoint,
        layers: [String]? = nil,
        filter: String? = nil,
        completion: @escaping (Result<String?, MTError>) -> Void
    ) {
        Task {
            do {
                let result = try await queryRenderedFeatures(at: point, layers: layers, filter: filter)
                completion(.success(result))
            } catch {
                if let error = error as? MTError {
                    completion(.failure(error))
                } else {
                    completion(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    /// Returns an array of GeoJSON Feature objects representing visible features in a given bounding box.
    ///
    /// - Parameters:
    ///   - rect: The bounding box at which to query for features.
    ///   - layers: Optional list of layer IDs to filter the query.
    ///   - filter: Optional filter to apply to the query (MapLibre filter expression).
    /// - Returns: A JSON string representing the array of features.
    public func queryRenderedFeatures(
        in rect: CGRect,
        layers: [String]? = nil,
        filter: String? = nil
    ) async throws -> String? {
        guard let webViewExecutor = webViewExecutor else {
            throw MTError.bridgeNotLoaded
        }

        let returnTypeValue = try await webViewExecutor.execute(
            QueryRenderedFeaturesInRect(rect: rect, layers: layers, filter: filter)
        )

        switch returnTypeValue {
        case .string(let value):
            return value
        default:
            return nil
        }
    }

    /// Returns an array of GeoJSON Feature objects representing visible features in a given bounding box.
    ///
    /// - Parameters:
    ///   - rect: The bounding box at which to query for features.
    ///   - layers: Optional list of layer IDs to filter the query.
    ///   - filter: Optional filter to apply to the query (MapLibre filter expression).
    ///   - completion: A completion block with the JSON string representing the array of features, or an error.
    public func queryRenderedFeatures(
        in rect: CGRect,
        layers: [String]? = nil,
        filter: String? = nil,
        completion: @escaping (Result<String?, MTError>) -> Void
    ) {
        Task {
            do {
                let result = try await queryRenderedFeatures(in: rect, layers: layers, filter: filter)
                completion(.success(result))
            } catch {
                if let error = error as? MTError {
                    completion(.failure(error))
                } else {
                    completion(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    /// Returns an array of GeoJSON Feature objects representing features in a given source.
    ///
    /// - Parameters:
    ///   - sourceId: The ID of the source.
    ///   - sourceLayer: The name of the source layer.
    ///   - filter: Optional filter to apply to the query (MapLibre filter expression).
    /// - Returns: A JSON string representing the array of features.
    public func querySourceFeatures(
        sourceId: String,
        sourceLayer: String? = nil,
        filter: String? = nil
    ) async throws -> String? {
        guard let webViewExecutor = webViewExecutor else {
            throw MTError.bridgeNotLoaded
        }

        let returnTypeValue = try await webViewExecutor.execute(
            QuerySourceFeatures(sourceId: sourceId, sourceLayer: sourceLayer, filter: filter)
        )

        switch returnTypeValue {
        case .string(let value):
            return value
        default:
            return nil
        }
    }

    /// Returns an array of GeoJSON Feature objects representing features in a given source.
    ///
    /// - Parameters:
    ///   - sourceId: The ID of the source.
    ///   - sourceLayer: The name of the source layer.
    ///   - filter: Optional filter to apply to the query (MapLibre filter expression).
    ///   - completion: A completion block with the JSON string representing the array of features, or an error.
    public func querySourceFeatures(
        sourceId: String,
        sourceLayer: String? = nil,
        filter: String? = nil,
        completion: @escaping (Result<String?, MTError>) -> Void
    ) {
        Task {
            do {
                let result = try await querySourceFeatures(
                    sourceId: sourceId,
                    sourceLayer: sourceLayer,
                    filter: filter
                )
                completion(.success(result))
            } catch {
                if let error = error as? MTError {
                    completion(.failure(error))
                } else {
                    completion(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    /// Queries the terrain elevation at a given coordinate.
    ///
    /// - Parameter coordinates: The coordinates for which to retrieve the elevation.
    /// - Returns: The terrain elevation in meters, or nil if no elevation data is available at the given location.
    public func queryTerrainElevation(
        coordinates: CLLocationCoordinate2D
    ) async throws -> Double? {
        guard let webViewExecutor = webViewExecutor else {
            throw MTError.bridgeNotLoaded
        }

        let returnTypeValue = try await webViewExecutor.execute(
            QueryTerrainElevation(coordinates: coordinates)
        )

        switch returnTypeValue {
        case .double(let value):
            return value
        default:
            return nil
        }
    }

    /// Queries the terrain elevation at a given coordinate.
    ///
    /// - Parameters:
    ///   - coordinates: The coordinates for which to retrieve the elevation.
    ///   - completion: A completion block with the terrain elevation in meters, or nil if no data is available.
    public func queryTerrainElevation(
        coordinates: CLLocationCoordinate2D,
        completion: @escaping (Result<Double?, MTError>) -> Void
    ) {
        Task {
            do {
                let result = try await queryTerrainElevation(coordinates: coordinates)
                completion(.success(result))
            } catch {
                if let error = error as? MTError {
                    completion(.failure(error))
                } else {
                    completion(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    private func showErrorOverlay(message: String) {
        guard self.viewWithTag(9999) == nil else { return }

        let overlayView = UIView(frame: self.bounds)
        overlayView.tag = 9999
        overlayView.backgroundColor = UIColor.white
        overlayView.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        let label = UILabel()
        label.text = message
        label.textColor = UIColor.black
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false

        overlayView.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: overlayView.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: overlayView.trailingAnchor, constant: -16),
            label.centerYAnchor.constraint(equalTo: overlayView.centerYAnchor)
        ])

        self.addSubview(overlayView)
    }

    package func initializeMap() {
        Task {
            guard let apiKey = await MTConfig.shared.getAPIKey() else {
                let errorMessage = "Map Init Failed - API key not set! Call MTConfig.shared.setAPIKey first."
                MTLogger.log(
                    errorMessage,
                    type: .criticalError
                )

                await MainActor.run {
                    self.showErrorOverlay(message: errorMessage)
                }

                return
            }

            if let options {
                await MTConfig.shared.setSessionLogic(options.isSessionLogicEnabled, for: self)
            }

            let isSessionLogicEnabled = await MTConfig.shared.isSessionLogicEnabled

            initializedReferenceStyle = referenceStyleProxy
            initializedStyleVariant = styleVariantProxy

            do {
                try await _ = bridge?.execute(InitializeMap(
                    apiKey: apiKey,
                    options: options,
                    referenceStyle: referenceStyleProxy,
                    styleVariant: styleVariantProxy,
                    shouldEnableSessionLogic: isSessionLogicEnabled,
                    useEuEndpoints: MTConfig.shared.useEuEndpoints)
                )

                MTLogger.log("\(MTLogger.infoMarker) - Map Initialized Successfully", type: .info)
            } catch {
                MTLogger.log("\(error)", type: .criticalError)
            }
        }
    }

    package func setProxy(referenceStyle: MTMapReferenceStyle, styleVariant: MTMapStyleVariant?) {
        self.referenceStyleProxy = referenceStyle
        self.styleVariantProxy = styleVariant
    }

    package func addContentDelegate(_ contentDelegate: MTMapViewContentDelegate) {
        let delegate = MTWeakContentDelegate(delegate: contentDelegate)
        contentDelegates[delegate.id] = delegate
    }

    /// Registers a module to the map view.
    ///
    /// - Parameters:
    ///   - module: The module to be registered.
    public func registerModule(_ module: MTMapModule) {
        modules[module.id] = module
        module.onAttach(to: self)

        if isInitialized {
            module.onMapReady()
        }
    }
}

extension MTMapView: EventProcessorDelegate {
    package func eventProcessorDidDetectInvalidAPIKey(_ processor: EventProcessor) {
        let errorMessage = "Map Init Failed - API key is invalid or not authorized! Check MTConfig.shared.setAPIKey."
        MTLogger.log(errorMessage, type: .criticalError)
        showErrorOverlay(message: errorMessage)
    }

    package func eventProcessor(_ processor: EventProcessor, didTriggerEvent event: MTEvent, with data: MTData?) {
        MTLogger.log("MTEvent triggered: \(event)", type: .event)

        if event == .markerDidTap, let id = data?.id {
            let foundMarker = style?.findMarker(identifier: id)
            MTLogger.log("Marker click received for ID: \(id), foundMarker exists: \(foundMarker != nil)", type: .info)
            if let marker = foundMarker {
                marker.onTap?(marker)
            }
        }

        delegate?.mapView(self, didTriggerEvent: event, with: data)

        for contentDelegate in self.contentDelegates.values {
            if let delegate = contentDelegate.delegate {
                delegate.mapView(self, didTriggerEvent: event, with: data)
            } else {
                contentDelegates.removeValue(forKey: contentDelegate.id)
            }
        }

        if event == .didLoad {
            // Re-applying the style the map was initialized with would diff away
            // any sources/layers added right after load, so only do it if the proxy changed.
            let styleChanged = referenceStyleProxy != initializedReferenceStyle
                || styleVariantProxy != initializedStyleVariant
            style = MTStyle(
                for: self,
                with: referenceStyleProxy,
                and: styleVariantProxy,
                applyStyle: styleChanged
            )
        }

        if event == .isReady {
            isInitialized = true
            webContentProcessTerminationCount = 0

            // Fetch and store session ID in MTConfig
            Task {
                let sessionId = await getMaptilerSessionId()
                if !sessionId.isEmpty {
                    await MTConfig.shared.setMaptilerSessionId(sessionId)
                }
            }

            for module in modules.values {
                module.onMapReady()
            }

            delegate?.mapViewDidInitialize(self)
            didInitialize?()
        }

        if event == .isIdle, let style {
            style.processLayersQueueIfNeeded()
        }

        handleOptionsChange(event: event)
    }

    package func eventProcessor(
        _ processor: EventProcessor,
        didTriggerModuleEvent event: String,
        for moduleId: String,
        with data: [String: Any]?
    ) {
        modules[moduleId]?.onMessageReceived(event, with: data)
    }

    private func handleOptionsChange(event: MTEvent) {
        if event == .zoomDidEnd {
            getZoom { [weak self] result in
                switch result {
                case .success(let zoom):
                    self?.options?.setZoom(zoom)
                case .failure(let error):
                    MTLogger.log("\(error)", type: .error)
                }
            }
        } else if event == .dragDidEnd || event == .rotateDidEnd || event == .moveDidEnd {
            getCenter { [weak self] result in
                switch result {
                case .success(let center):
                    if self?.options?.center != center {
                        self?.options?.setCenter(center)
                    }
                case .failure(let error):
                    MTLogger.log("\(error)", type: .error)
                }
            }

            getPitch { [weak self] result in
                switch result {
                case .success(let pitch):
                    if self?.options?.pitch != pitch {
                        self?.options?.setPitch(pitch)
                    }
                case .failure(let error):
                    MTLogger.log("\(error)", type: .error)
                }
            }

            getBearing { [weak self] result in
                switch result {
                case .success(let bearing):
                    if self?.options?.bearing != bearing {
                        self?.options?.setBearing(bearing)
                    }
                case .failure(let error):
                    MTLogger.log("\(error)", type: .error)
                }
            }

            getRoll { [weak self] result in
                switch result {
                case .success(let roll):
                    if self?.options?.roll != roll {
                        self?.options?.setRoll(roll)
                    }
                case .failure(let error):
                    MTLogger.log("\(error)", type: .error)
                }
            }
        }
    }
}

extension MTMapView {
    @MainActor
    public func execute(command: MTCommand) async throws -> MTBridgeReturnType {
        guard let bridge = bridge else {
            throw MTError.bridgeNotLoaded
        }

        return try await bridge.execute(command)
    }

    package func runCommand(_ command: MTCommand, completion: ((Result<Void, MTError>) -> Void)? = nil) {
        Task { [bridge] in
            do {
                try await _ = bridge?.execute(command)
                completion?(.success(()))
            } catch {
                MTLogger.log("\(error)", type: .error)

                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    package func runCommandWithDoubleReturnValue(
        _ command: MTValueCommand,
        completion: ((Result<Double, MTError>) -> Void)? = nil
    ) {
        Task { [bridge] in
            do {
                guard let bridge = bridge else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                    return
                }
                let value = try await bridge.execute(command)

                if case .double(let commandValue) = value {
                    completion?(.success(commandValue))
                } else {
                    MTLogger.log("\(command) returned invalid type.", type: .error)
                    completion?(.failure(MTError.unsupportedReturnType(description: "Expected double, got NaN.")))
                }
            } catch {
                MTLogger.log("\(error)", type: .error)
                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    package func runCommandWithDoubleArrayReturnValue(
        _ command: MTValueCommand,
        completion: ((Result<[Double], MTError>) -> Void)? = nil
    ) {
        Task { [bridge] in
            do {
                guard let bridge = bridge else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                    return
                }
                let value = try await bridge.execute(command)

                if case .doubleArray(let commandValue) = value {
                    completion?(.success(commandValue))
                } else {
                    MTLogger.log("\(command) returned invalid type.", type: .error)
                    let errorDesc = "Expected [Double], got invalid type."
                    completion?(.failure(MTError.unsupportedReturnType(description: errorDesc)))
                }
            } catch {
                MTLogger.log("\(error)", type: .error)
                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    package func runCommandWithOptionalStringReturnValue(
        _ command: MTValueCommand,
        completion: ((Result<String?, MTError>) -> Void)? = nil
    ) {
        Task { [bridge] in
            do {
                guard let bridge = bridge else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                    return
                }
                let value = try await bridge.execute(command)

                if case .string(let commandValue) = value {
                    completion?(.success(commandValue))
                } else if case .null = value {
                    completion?(.success(nil))
                } else {
                    MTLogger.log("\(command) returned invalid type.", type: .error)
                    completion?(.failure(MTError.unsupportedReturnType(description: "Expected string or null.")))
                }
            } catch {
                MTLogger.log("\(error)", type: .error)
                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    package func runCommandWithStringReturnValue(
        _ command: MTValueCommand,
        completion: ((Result<String, MTError>) -> Void)? = nil
    ) {
        Task { [bridge] in
            do {
                guard let bridge = bridge else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                    return
                }
                let value = try await bridge.execute(command)

                if case .string(let commandValue) = value {
                    completion?(.success(commandValue))
                } else {
                    MTLogger.log("\(command) returned invalid type.", type: .error)
                    let errorDesc = "Expected string, got \(value)."
                    completion?(.failure(MTError.unsupportedReturnType(description: errorDesc)))
                }
            } catch {
                MTLogger.log("\(error)", type: .error)
                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    package func runCommandWithProjectionReturnValue(
        _ command: MTValueCommand,
        completion: ((Result<MTProjectionType, MTError>) -> Void)? = nil
    ) {
        Task { [weak self, bridge] in
            do {
                guard let bridge = bridge else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                    return
                }
                let value = try await bridge.execute(command)

                if let projection = value.projectionValue {
                    if let self = self { self.options?.setProjection(projection) }
                    completion?(.success(projection))
                } else {
                    MTLogger.log("\(command) returned invalid type.", type: .error)
                    let description = "Expected projection type but received \(String(describing: value))."
                    completion?(.failure(MTError.unsupportedReturnType(description: description)))
                }
            } catch {
                MTLogger.log("\(error)", type: .error)
                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    package func runCommandWithBoolReturnValue(
        _ command: MTValueCommand,
        completion: ((Result<Bool, MTError>) -> Void)? = nil
    ) {
        Task { [bridge] in
            do {
                guard let bridge = bridge else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                    return
                }
                let value = try await bridge.execute(command)

                if let commandValue = value.boolValue {
                    completion?(.success(commandValue))
                } else {
                    MTLogger.log("\(command) returned invalid type.", type: .error)
                    completion?(.failure(MTError.unsupportedReturnType(description: "Expected bool, got unknown.")))
                }
            } catch {
                MTLogger.log("\(error)", type: .error)
                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    package func runCommandWithCoordinateReturnValue(
        _ command: MTValueCommand,
        completion: ((Result<CLLocationCoordinate2D, MTError>) -> Void)? = nil
    ) {
        Task { [bridge] in
            do {
                guard let bridge = bridge else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                    return
                }
                let value = try await bridge.execute(command)

                if case .stringDoubleDict(let commandValue) = value {
                    if let lat = commandValue["lat"], let lng = commandValue["lng"] {
                        let coordinates = CLLocationCoordinate2D(latitude: lat, longitude: lng)
                        completion?(.success(coordinates))
                    } else if let x = commandValue["x"], let y = commandValue["y"] {
                        let coordinates = CLLocationCoordinate2D(latitude: x, longitude: y)
                        completion?(.success(coordinates))
                    } else {
                        completion?(
                            .failure(
                                MTError.unsupportedReturnType(description: "Expected Coordinates, got invalid type.")
                            )
                        )
                    }
                } else {
                    MTLogger.log("\(command) returned invalid type.", type: .error)
                    completion?(
                        .failure(
                            MTError.unsupportedReturnType(description: "Expected Coordinates, got invalid type.")
                        )
                    )
                }
            } catch {
                MTLogger.log("\(error)", type: .error)
                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    package func runCommandWithPointReturnValue(
        _ command: MTValueCommand,
        completion: ((Result<MTPoint, MTError>) -> Void)? = nil
    ) {
        Task { [bridge] in
            do {
                guard let bridge = bridge else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                    return
                }
                let value = try await bridge.execute(command)

                if case .stringDoubleDict(let commandValue) = value {
                    if let x = commandValue["x"], let y = commandValue["y"] {
                        let point = MTPoint(x: x, y: y)
                        completion?(.success(point))
                    } else {
                        MTLogger.log("\(command) returned invalid type.", type: .error)
                        completion?(
                            .failure(
                                MTError.unsupportedReturnType(description: "Expected Point, got invalid type.")
                            )
                        )
                    }
                } else {
                    MTLogger.log("\(command) returned invalid type.", type: .error)
                    completion?(
                        .failure(
                            MTError.unsupportedReturnType(description: "Expected Point, got invalid type.")
                        )
                    )
                }
            } catch {
                MTLogger.log("\(error)", type: .error)
                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    package func runCommandWithBoundsReturnValue(
        _ command: MTValueCommand,
        completion: ((Result<MTBounds, MTError>) -> Void)? = nil
    ) {
        Task { [weak self, bridge] in
            do {
                guard let bridge = bridge else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                    return
                }
                let value = try await bridge.execute(command)

                if case .string(let commandValue) = value, let bounds = self?.decodeBounds(from: commandValue) {
                    completion?(.success(bounds))
                } else {
                    MTLogger.log("\(command) returned invalid type.", type: .error)
                    completion?(
                        .failure(
                            MTError.unsupportedReturnType(
                                description: "Expected bounds encoded as JSON string, got invalid type."
                            )
                        )
                    )
                }
            } catch {
                MTLogger.log("\(error)", type: .error)
                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    package func runCommandWithOptionalBoundsReturnValue(
        _ command: MTValueCommand,
        completion: ((Result<MTBounds?, MTError>) -> Void)? = nil
    ) {
        Task { [weak self, bridge] in
            do {
                guard let bridge = bridge else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                    return
                }
                let value = try await bridge.execute(command)

                switch value {
                case .string(let commandValue):
                    if commandValue == "null" {
                        completion?(.success(nil))
                    } else if let bounds = self?.decodeBounds(from: commandValue) {
                        completion?(.success(bounds))
                    } else {
                        MTLogger.log("\(command) returned invalid type.", type: .error)
                        completion?(
                            .failure(
                                MTError.unsupportedReturnType(
                                    description: "Expected bounds encoded as JSON string, got invalid type."
                                )
                            )
                        )
                    }
                case .null:
                    completion?(.success(nil))
                default:
                    MTLogger.log("\(command) returned invalid type.", type: .error)
                    completion?(
                        .failure(
                            MTError.unsupportedReturnType(
                                description: "Expected bounds encoded as JSON string, got invalid type."
                            )
                        )
                    )
                }
            } catch {
                MTLogger.log("\(error)", type: .error)
                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    package func runCommandWithPaddingReturnValue(
        _ command: MTValueCommand,
        completion: ((Result<MTPaddingOptions, MTError>) -> Void)? = nil
    ) {
        Task { [bridge] in
            do {
                guard let bridge = bridge else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                    return
                }
                let value = try await bridge.execute(command)
                switch value {
                case .stringDoubleDict(let dict):
                    let padding = MTPaddingOptions(
                        left: dict["left"],
                        top: dict["top"],
                        right: dict["right"],
                        bottom: dict["bottom"]
                    )
                    completion?(.success(padding))
                default:
                    MTLogger.log("\(command) returned invalid type.", type: .error)
                    completion?(
                        .failure(
                            MTError.unsupportedReturnType(
                                description: "Expected dictionary with padding values, got invalid type."
                            )
                        )
                    )
                }
            } catch {
                MTLogger.log("\(error)", type: .error)
                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    package func runCommandWithCameraOptionsReturnValue(
        _ command: MTValueCommand,
        completion: ((Result<MTCameraOptions, MTError>) -> Void)? = nil
    ) {
        Task { [bridge] in
            do {
                guard let bridge = bridge else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                    return
                }
                let value = try await bridge.execute(command)
                switch value {
                case .string(let jsonString):
                    if jsonString == "null" {
                        completion?(
                            .failure(
                                MTError.unsupportedReturnType(
                                    description: "Got null, expected MTCameraOptions"
                                )
                            )
                        )
                        return
                    }
                    guard let data = jsonString.data(using: .utf8) else {
                        completion?(
                            .failure(
                                MTError.unsupportedReturnType(
                                    description: "Failed to parse MTCameraOptions JSON string"
                                )
                            )
                        )
                        return
                    }
                    do {
                        let options = try JSONDecoder().decode(MTCameraOptions.self, from: data)
                        completion?(.success(options))
                    } catch {
                        MTLogger.log("Error decoding camera options: \(error)", type: .error)
                        completion?(
                            .failure(
                                MTError.unsupportedReturnType(
                                    description: "Failed to parse MTCameraOptions JSON: \(error)"
                                )
                            )
                        )
                    }
                default:
                    MTLogger.log("\(command) returned invalid type.", type: .error)
                    completion?(
                        .failure(
                            MTError.unsupportedReturnType(
                                description: "Expected string, got invalid type."
                            )
                        )
                    )
                }
            } catch {
                MTLogger.log("\(error)", type: .error)
                if let error = error as? MTError {
                    completion?(.failure(error))
                } else {
                    completion?(.failure(MTError.bridgeNotLoaded))
                }
            }
        }
    }

    private func decodeBounds(from string: String) -> MTBounds? {
        guard let data = string.data(using: .utf8) else {
            return nil
        }

        do {
            let coordinates = try JSONDecoder().decode([[Double]].self, from: data)

            guard coordinates.count == 2,
                coordinates[0].count >= 2,
                coordinates[1].count >= 2 else {
                return nil
            }

            let southWest = CLLocationCoordinate2D(latitude: coordinates[0][1], longitude: coordinates[0][0])
            let northEast = CLLocationCoordinate2D(latitude: coordinates[1][1], longitude: coordinates[1][0])

            return MTBounds(southWest: southWest, northEast: northEast)
        } catch {
            MTLogger.log("Failed to decode bounds from string: \(string).", type: .error)
            return nil
        }
    }
}

public extension MTMapView {
    /// Pins the map view to its superview edges using auto layout.
    ///
    /// - Note: Map view must be added to the superview before calling the function.
    func pinToSuperviewEdges() {
        guard let superview else {
            return
        }

        translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            topAnchor.constraint(equalTo: superview.topAnchor),
            leadingAnchor.constraint(equalTo: superview.leadingAnchor),
            bottomAnchor.constraint(equalTo: superview.bottomAnchor),
            trailingAnchor.constraint(equalTo: superview.trailingAnchor)
        ])
    }
}
