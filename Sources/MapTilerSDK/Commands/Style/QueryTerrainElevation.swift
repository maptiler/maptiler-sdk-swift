//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  QueryTerrainElevation.swift
//  MapTilerSDK
//

import CoreLocation

package struct QueryTerrainElevation: MTValueCommand {
    var coordinates: CLLocationCoordinate2D

    package func toJS() -> JSString {
        let lngStr = String(format: "%.6f", locale: Locale(identifier: "en_US"), coordinates.longitude)
        let latStr = String(format: "%.6f", locale: Locale(identifier: "en_US"), coordinates.latitude)
        return "\(MTBridge.mapObject).queryTerrainElevation([\(lngStr), \(latStr)]);"
    }
}
