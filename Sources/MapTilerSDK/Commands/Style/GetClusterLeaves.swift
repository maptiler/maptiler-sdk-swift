//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  GetClusterLeaves.swift
//  MapTilerSDK
//

package struct GetClusterLeaves: MTValueCommand {
    var sourceId: String
    var clusterId: Int
    var limit: Int
    var offset: Int

    package func toJS() -> JSString {
        let jsSource = "\(MTBridge.mapObject).getSource(\(sourceId.toJSStringLiteral()))"
        return "JSON.stringify(await \(jsSource).getClusterLeaves(\(clusterId), \(limit), \(offset)));"
    }
}
