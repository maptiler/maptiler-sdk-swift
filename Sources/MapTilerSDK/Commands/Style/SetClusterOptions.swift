//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  SetClusterOptions.swift
//  MapTilerSDK
//

import Foundation

package struct SetClusterOptions: MTCommand {
    var sourceId: String
    var isCluster: Bool?
    var clusterMaxZoom: Double?
    var clusterRadius: Double?

    package func toJS() -> JSString {
        struct Options: Codable {
            let cluster: Bool?
            let clusterMaxZoom: Double?
            let clusterRadius: Double?
        }
        let opts = Options(cluster: isCluster, clusterMaxZoom: clusterMaxZoom, clusterRadius: clusterRadius)
        let json = opts.toJSON() ?? "{}"
        return "\(MTBridge.mapObject).getSource(\(sourceId.toJSStringLiteral())).setClusterOptions(\(json));"
    }
}
