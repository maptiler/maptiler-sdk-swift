//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  GetPaintProperty.swift
//  MapTilerSDK
//

package struct GetPaintProperty: MTValueCommand {
    let layerId: String
    let name: String

    package func toJS() -> String {
        let layer = layerId.toJSStringLiteral()
        let property = name.toJSStringLiteral()
        return "JSON.stringify(\(MTBridge.mapObject).getPaintProperty(\(layer), \(property))) ?? 'null';"
    }
}
