//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  SetGeoJSONDataToSource.swift
//  MapTilerSDK
//

import Foundation

package struct SetGeoJSONDataToSource: MTCommand {
    var sourceId: String
    var geoJSON: String

    package func toJS() -> JSString {
        let b64 = Data(geoJSON.utf8).base64EncodedString()
        return "\(MTBridge.mapObject).getSource(\(sourceId.toJSStringLiteral())).setData(JSON.parse(atob('\(b64)')));"
    }
}
