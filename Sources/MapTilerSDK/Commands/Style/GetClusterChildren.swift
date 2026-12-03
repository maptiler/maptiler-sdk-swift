//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  GetClusterChildren.swift
//  MapTilerSDK
//

package struct GetClusterChildren: MTValueCommand {
    var sourceId: String
    var clusterId: Int

    package func toJS() -> JSString {
        "JSON.stringify(await \(MTBridge.mapObject).getSource('\(sourceId)').getClusterChildren(\(clusterId)));"
    }
}
