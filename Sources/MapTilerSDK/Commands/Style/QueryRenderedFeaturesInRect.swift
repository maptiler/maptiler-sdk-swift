//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  QueryRenderedFeaturesInRect.swift
//  MapTilerSDK
//

import Foundation

package struct QueryRenderedFeaturesInRect: MTValueCommand {
    var rect: CGRect
    var layers: [String]?
    var filter: String?

    package func toJS() -> JSString {
        var options: [String: Any] = [:]
        if let layers = layers {
            options["layers"] = layers
        }
        if let filter = filter {
            options["filter"] = filter
        }

        let optionsJson: String
        if options.isEmpty {
            optionsJson = "{}"
        } else {
            if let data = try? JSONSerialization.data(withJSONObject: options),
                let jsonString = String(data: data, encoding: .utf8) {
                optionsJson = jsonString
            } else {
                optionsJson = "{}"
            }
        }

        // Use array [[x1, y1], [x2, y2]] and invariant locale for decimals
        let x1Str = String(format: "%.6f", locale: Locale(identifier: "en_US"), rect.minX)
        let y1Str = String(format: "%.6f", locale: Locale(identifier: "en_US"), rect.minY)
        let x2Str = String(format: "%.6f", locale: Locale(identifier: "en_US"), rect.maxX)
        let y2Str = String(format: "%.6f", locale: Locale(identifier: "en_US"), rect.maxY)

        let array = "[[\(x1Str), \(y1Str)], [\(x2Str), \(y2Str)]]"
        return "JSON.stringify(\(MTBridge.mapObject).queryRenderedFeatures(\(array), \(optionsJson)));"
    }
}
