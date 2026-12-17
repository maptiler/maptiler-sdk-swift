//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  SetPaintProperty.swift
//  MapTilerSDK
//

package struct SetPaintProperty: MTCommand {
    let layerId: String
    let name: String
    let value: MTPropertyValue

    package func toJS() -> JSString {
        let layer = layerId.toJSStringLiteral()
        let property = name.toJSStringLiteral()
        return "\(MTBridge.mapObject).setPaintProperty(\(layer), \(property), \(value.toJS()));"
    }
}
