//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTMapView+Location.swift
//  MapTilerSDKLocation
//

@_exported import MapTilerSDK
import CoreLocation

extension MTMapView {
    /// Location manager initialized via initLocationTracking.
    public var locationManager: MTLocationManager? {
        locationManagerStorage as? MTLocationManager
    }

    /// Initializes location tracking manager.
    ///
    /// In order to track user location you have to initialize the MLLocationManager,
    /// add necessary Privacy Location messages to Info.plist, subscribe to MTLocationManagerDelegate
    /// and start location updates and/or request location once via the locationManager property on MTMapView.
    /// - Parameters:
    ///    - manager: Optional external CLLocationManager to use.
    ///    - accuracy: Optional desired accuracy to use.
    public func initLocationTracking(using manager: CLLocationManager? = nil, accuracy: CLLocationAccuracy? = nil) {
        let locationManager = MTLocationManager(using: manager, accuracy: accuracy)
        locationManager.delegate = self
        locationManagerStorage = locationManager
    }
}

extension MTMapView: MTLocationManagerDelegate {
    public func didUpdateLocation(_ location: CLLocation) {
        delegate?.mapView(self, didUpdateLocation: location)
    }

    public func didFailWithError(_ error: Error) {
        MTLogger.log("MTLocationManager didFailWithError \(error)", type: .error)
    }
}
