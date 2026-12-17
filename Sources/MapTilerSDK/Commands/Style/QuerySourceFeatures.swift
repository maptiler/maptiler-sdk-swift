//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  QuerySourceFeatures.swift
//  MapTilerSDK
//

import Foundation

package struct QuerySourceFeatures: MTValueCommand {
    var sourceId: String
    var sourceLayer: String?
    var filter: String?

    package func toJS() -> JSString {
        var options: [String: Any] = [:]
        if let sourceLayer = sourceLayer {
            options["sourceLayer"] = sourceLayer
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

        let source = sourceId.toJSStringLiteral()
        return "JSON.stringify(\(MTBridge.mapObject).querySourceFeatures(\(source), \(optionsJson)));"
    }
}
