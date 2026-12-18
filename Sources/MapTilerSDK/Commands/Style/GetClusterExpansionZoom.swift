//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  GetClusterExpansionZoom.swift
//  MapTilerSDK
//

package struct GetClusterExpansionZoom: MTValueCommand {
    var sourceId: String
    var clusterId: Int

    package func toJS() -> JSString {
        "await \(MTBridge.mapObject).getSource(\(sourceId.toJSStringLiteral())).getClusterExpansionZoom(\(clusterId));"
    }
}
