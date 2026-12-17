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
        let sourceRef = "\(MTBridge.mapObject).getSource(\(sourceId.toJSStringLiteral()))"
        return "JSON.stringify(await \(sourceRef).getClusterChildren(\(clusterId)));"
    }
}
