//
//  MainViewController.swift
//  MapTilerMobileDemo
//

import UIKit
import CoreLocation
import SwiftUI
import Combine
import MapTilerSDKLocation

class MainViewController: UIViewController {
    enum Constants {
        static let unterageriCoordinates = CLLocationCoordinate2D(latitude: 47.137765, longitude: 8.581651)
        static let brnoCoordinates = CLLocationCoordinate2D(latitude: 49.212596, longitude: 16.626576)
        static let defaultZoomLevel = 14.0
    }

    @IBOutlet private weak var mapView: MTMapView! {
        didSet {
            mapView.delegate = self
            mapView.options = MTMapOptions(
                space: .config(MTSpace(preset: .milkywayColored)),
                halo: .enabled(true)
            )
        }
    }

    @IBOutlet private weak var mapControlView: MapControlView! {
        didSet {
            mapControlView.delegate = self
        }
    }

    @IBOutlet private weak var mapZoomControlView: MapZoomControlView! {
        didSet {
            mapZoomControlView.delegate = self
        }
    }

    @IBOutlet private weak var mapProjectionControlView: MapProjectionControlView! {
        didSet {
            mapProjectionControlView.delegate = self
        }
    }

    @IBOutlet private weak var jumpContainerView: UIView!
    @IBOutlet private weak var benchmarkButton: UIButton!
    @IBOutlet private weak var loadingActivityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var layerViewLeadingConstraint: NSLayoutConstraint!
    @IBOutlet private weak var layersButton: UIButton!

    @IBOutlet private weak var layerView: LayerView! {
        didSet {
            layerView.delegate = self
        }
    }

    private var dataModel = JumpDataModel()
    private var cancellables = Set<AnyCancellable>()

    private var globeEnabled = false
    private var terrainEnabled = false

    private var layerViewIsVisible = false
    private var isTrackingLocation = false
    private var shouldCenterOnLocation = false
    private var userLocationMarker: MTMarker?
    private let buildingDimmer = BuildingDimmer()

    var contoursLayer: MTLineLayer!
    var aerowayLayer: MTFillLayer!
    var placeLayer: MTSymbolLayer!
    var satelliteLayer: MTRasterLayer!

    private var openMapSource: MTVectorTileSource?
    private var contoursSource: MTVectorTileSource?
    private var satelliteSource: MTRasterTileSource?

    override func viewDidLoad() {
        super.viewDidLoad()

        setUpJumpView()
        setUpLoadingActivityIndicator()
        setUpLongPress()

        setUpLayers()
        setUpLegendButton()
        setUpLocationButton()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        AppDelegate.AppUtility.lockOrientationAndRotate(.portrait)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        AppDelegate.AppUtility.lockOrientation(.all)
    }

    private func setUpLayers() {
        contoursLayer = MTLineLayer(identifier: "contourslayer", sourceIdentifier: "contourssource")
        contoursLayer.color = .brown
        contoursLayer.width = 1
        contoursLayer.sourceLayer = "contour_ft"

        aerowayLayer = MTFillLayer(identifier: "aerowaylayer", sourceIdentifier: "openmapsource")
        aerowayLayer.color = .lightGray
        aerowayLayer.sourceLayer = "aeroway"

        placeLayer = MTSymbolLayer(identifier: "placelayer", sourceIdentifier: "openmapsource")
        placeLayer.icon = UIImage(named: "maptiler-marker")
        placeLayer.sourceLayer = "place"

        satelliteLayer = MTRasterLayer(identifier: "satellitelayer", sourceIdentifier: "satellitesource")
        satelliteLayer.opacity = 0.7
    }

    private func setUpLegendButton() {
        var configuration = UIButton.Configuration.filled()
        configuration.image = UIImage(systemName: "list.bullet.rectangle")
        configuration.baseForegroundColor = UIColor(white: 0.33, alpha: 1)
        configuration.baseBackgroundColor = .white

        let legendButton = UIButton(configuration: configuration, primaryAction: UIAction { [weak self] _ in
            self?.presentLegend()
        })
        legendButton.accessibilityLabel = "Legend"
        legendButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(legendButton)

        NSLayoutConstraint.activate([
            legendButton.leadingAnchor.constraint(equalTo: layersButton.trailingAnchor, constant: 8),
            legendButton.centerYAnchor.constraint(equalTo: layersButton.centerYAnchor),
            legendButton.heightAnchor.constraint(equalTo: layersButton.heightAnchor)
        ])
    }

    /// Presents the legend as a half height sheet
    private func presentLegend() {
        let viewModel = LegendViewModel(mapView: mapView, buildingDimmer: buildingDimmer)
        let legendView = LegendView(viewModel: viewModel) { [weak self] in
            self?.dismiss(animated: true) {
                self?.presentLayersShowcase()
            }
        }
        let legendController = UIHostingController(rootView: legendView)

        if let sheet = legendController.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.largestUndimmedDetentIdentifier = .medium
            sheet.prefersGrabberVisible = true
        }

        present(legendController, animated: true)
    }

    /// Presents the layers showcase full screen, hiding the tab bar.
    private func presentLayersShowcase() {
        let showcaseController = UIHostingController(rootView: LayersShowcaseView { [weak self] in
            self?.dismiss(animated: true)
        })
        showcaseController.modalPresentationStyle = .fullScreen
        present(showcaseController, animated: true)
    }

    private func setUpLongPress() {
        let longPressRecognizer = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress))
        longPressRecognizer.minimumPressDuration = 0.5
        longPressRecognizer.delaysTouchesBegan = true

        self.jumpContainerView.addGestureRecognizer(longPressRecognizer)
    }

    @objc func handleLongPress(_ gestureRecognizer: UILongPressGestureRecognizer) {
        benchmarkButton.isHidden = false
    }

    private func setUpJumpView() {
        let jumpHostingController = UIHostingController(rootView: JumpView(dataModel: dataModel))
        addChild(jumpHostingController)

        jumpHostingController.view.backgroundColor = .clear
        jumpHostingController.view.frame = jumpContainerView.bounds
        jumpContainerView.addSubview(jumpHostingController.view)

        jumpHostingController.didMove(toParent: self)

        observeJumpCoordinates()
    }

    private func setUpLoadingActivityIndicator() {
        loadingActivityIndicator.startAnimating()
        loadingActivityIndicator.hidesWhenStopped = true
    }

    private func observeJumpCoordinates() {
        dataModel.$jumpCoordinates
            .compactMap { $0 }
            .sink { [weak self] coordinates in
                self?.jumpTo(coordinates)
            }
            .store(in: &cancellables)
    }

    private func jumpTo(_ coordinates: CLLocationCoordinate2D) {
        Task {
            await mapView.jumpTo(coordinates, options: nil)
        }
    }

    private func addSources() {
        Task {
            do {
                try await addOnlineSources()
            } catch {
                print("addSource failed with \(error)")
            }
        }
    }

    private func addOnlineSources() async throws {
        if let mapTilerAPIKey = await MTConfig.shared.getAPIKey() {
            if let openMapURL = URL(
                string: "\(MTConfig.shared.apiURL)tiles/v3-openmaptiles/tiles.json?key=\(mapTilerAPIKey)"
            ) {
                openMapSource = MTVectorTileSource(identifier: "openmapsource", url: openMapURL)
                if let openMapSource {
                    try await mapView.style?.addSource(openMapSource)
                }
            }

            if let contoursURL = URL(
                string: "\(MTConfig.shared.apiURL)tiles/contours-v2/tiles.json?key=\(mapTilerAPIKey)"
            ) {
                contoursSource = MTVectorTileSource(identifier: "contourssource", url: contoursURL)
                if let contoursSource {
                    try await mapView.style?.addSource(contoursSource)
                }
            }

            // Satellite raster source (TileJSON)
            if let satelliteURL = URL(
                string: "\(MTConfig.shared.apiURL)tiles/satellite/tiles.json?key=\(mapTilerAPIKey)"
            ) {
                satelliteSource = MTRasterTileSource(identifier: "satellitesource", url: satelliteURL)
                if let satelliteSource {
                    try await mapView.style?.addSource(satelliteSource)
                }
            }
        }
    }

    @IBAction func layersButtonTouchUpInside(_ sender: UIButton) {
        layerViewLeadingConstraint.constant = layerViewIsVisible ? -layerView.frame.width : 0
        layerViewIsVisible = !layerViewIsVisible

        UIView.animate(withDuration: 0.8) { [weak self] in
            self?.view.layoutIfNeeded()
        }
    }
}

extension MainViewController {
    private func setUpLocationButton() {
        var configuration = UIButton.Configuration.filled()
        configuration.image = UIImage(systemName: "location")
        configuration.baseForegroundColor = UIColor(white: 0.33, alpha: 1)
        configuration.baseBackgroundColor = .white
        configuration.cornerStyle = .capsule

        let locationButton = UIButton(configuration: configuration)
        locationButton.addAction(UIAction { [weak self, weak locationButton] _ in
            self?.toggleLocationTracking()
            locationButton?.configuration?.image = UIImage(
                systemName: self?.isTrackingLocation == true ? "location.fill" : "location"
            )
        }, for: .primaryActionTriggered)
        locationButton.accessibilityLabel = "My Location"
        locationButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(locationButton)

        NSLayoutConstraint.activate([
            locationButton.topAnchor.constraint(equalTo: mapZoomControlView.bottomAnchor, constant: 12),
            locationButton.centerXAnchor.constraint(equalTo: mapZoomControlView.centerXAnchor),
            locationButton.widthAnchor.constraint(equalToConstant: 44),
            locationButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    /// Starts or stops location tracking, centering the map on the first update after starting.
    /// The user location marker is removed when tracking stops.
    private func toggleLocationTracking() {
        if mapView.locationManager == nil {
            mapView.initLocationTracking()
        }

        isTrackingLocation.toggle()

        if isTrackingLocation {
            shouldCenterOnLocation = true
            mapView.locationManager?.startLocationUpdates()
        } else {
            mapView.locationManager?.stopLocationUpdates()
            removeUserLocationMarker()
        }
    }

    /// Adds the user location marker on the first update and moves it on subsequent ones.
    private func updateUserLocationMarker(to coordinates: CLLocationCoordinate2D) {
        Task {
            if let userLocationMarker {
                await userLocationMarker.setCoordinates(coordinates, in: mapView)
            } else {
                let marker = MTMarker(coordinates: coordinates, color: .blue)
                userLocationMarker = marker
                await mapView.addMarker(marker)
            }
        }
    }

    private func removeUserLocationMarker() {
        guard let marker = userLocationMarker else {
            return
        }

        userLocationMarker = nil
        Task {
            await mapView.removeMarker(marker)
        }
    }
}

extension MainViewController: MapControlViewDelegate {
    func mapControlViewDidTapFlyTo(_ mapControlView: MapControlView) {
        Task {
            let unterageriCoordinates: CLLocationCoordinate2D = Constants.unterageriCoordinates

            await mapView.flyTo(unterageriCoordinates, options: nil, animationOptions: nil)
        }
    }

    func mapControlViewDidTapEaseTo(_ mapControlView: MapControlView) {
        Task {
            let brnoCoordinates: CLLocationCoordinate2D = Constants.brnoCoordinates
            let options = MTCameraOptions(zoom: Constants.defaultZoomLevel)

            await mapView.easeTo(brnoCoordinates, options: options, animationOptions: nil)
        }
    }

    func mapControlView(_ mapControlView: MapControlView, didSelectBearing bearing: Double) {
        Task {
            await mapView.setBearing(bearing)
        }
    }
}

extension MainViewController: MapZoomControlViewDelegate {
    func mapZoomControlViewDidTapZoomIn(_ mapZoomControlView: MapZoomControlView) {
        Task {
            await mapView.zoomIn()
        }
    }

    func mapZoomControlViewDidTapZoomOut(_ mapZoomControlView: MapZoomControlView) {
        Task {
            await mapView.zoomOut()
        }
    }
}

extension MainViewController: MapProjectionControlViewDelegate {
    func mapProjectionControlViewDidTapEnableGlobe(_ mapProjectionControlView: MapProjectionControlView) {
        Task {
            if globeEnabled {
                await mapView.enableMercatorProjection()
            } else {
                await mapView.enableGlobeProjection()
            }

            globeEnabled = !globeEnabled
        }
    }

    func mapProjectionControlViewDidTapEnableTerrain(_ mapProjectionControlView: MapProjectionControlView) {
        Task {
            if terrainEnabled {
                await mapView.disableTerrain()
            } else {
                await mapView.enableTerrain()
            }

            terrainEnabled = !terrainEnabled
        }
    }
}

extension MainViewController: MTMapViewDelegate {
    func mapViewDidInitialize(_ mapView: MTMapView) {
        print("-------------------------")
        print(">>> MapTiler SDK Demo <<<")
        print("--- Map Initialized ---")
        print("-------------------------")

        loadingActivityIndicator.stopAnimating()

// *** Uncomment for benchmark or use long press on jump view ***
//        Task {
//            benchmarkButton.isHidden = false
//            await MTConfig.shared.setLogLevel(.none)
//        }
// *** ***
    }

    func mapView(_ mapView: MTMapView, didTriggerEvent event: MTEvent, with data: MTData?) {
        if event == .isReady {
            addSources()
        }
    }

    func mapView(_ mapView: MTMapView, didUpdateLocation location: CLLocation) {
        print("Device Coordinates: \(location.coordinate.latitude) - \(location.coordinate.longitude)")

        updateUserLocationMarker(to: location.coordinate)

        if shouldCenterOnLocation {
            shouldCenterOnLocation = false
            Task {
                await mapView.easeTo(location.coordinate, options: nil, animationOptions: nil)
            }
        }
    }
}

extension MainViewController: LayerViewDelegate {
    func layerView(_ layerView: LayerView, didUpdateLayerState state: Bool, layer: LayerType) {
        switch layer {
        case .contours:
            updateLayer(contoursLayer, for: state)
        case .aeroway:
            updateLayer(aerowayLayer, for: state)
        case .place:
            updateLayer(placeLayer, for: state)
        case .satellite:
            updateLayer(satelliteLayer, for: state)
        }
    }

    private func updateLayer(_ layer: MTLayer, for state: Bool) {
        Task {
            if state {
                do {
                    try await mapView.style?.addLayer(layer)
                } catch {
                    print("addLayer failed with \(error)")
                }
            } else {
                do {
                    try await mapView.style?.removeLayer(layer)
                } catch {
                    print("removeLayer failed with \(error)")
                }
            }
        }
    }
}
