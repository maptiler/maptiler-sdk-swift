//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  UpdateDataInSource.swift
//  MapTilerSDK
//

import Foundation

package struct UpdateDataInSource: MTCommand {
    var sourceId: String
    var diff: MTGeoJSONSourceDiff

    package func toJS() -> JSString {
        var parts: [String] = []
        if let add = diff.add, !add.isEmpty {
            let addArrayStr = "[\(add.joined(separator: ","))]"
            parts.append("add: JSON.parse(atob('\(Data(addArrayStr.utf8).base64EncodedString())'))")
        }
        if let update = diff.update, !update.isEmpty {
            let updateArrayStr = "[\(update.joined(separator: ","))]"
            parts.append("update: JSON.parse(atob('\(Data(updateArrayStr.utf8).base64EncodedString())'))")
        }
        if let remove = diff.remove, !remove.isEmpty {
            if let removeData = try? JSONEncoder().encode(remove),
                let removeStr = String(data: removeData, encoding: .utf8) {
                parts.append("remove: \(removeStr)")
            }
        }

        let sourceRef = "\(MTBridge.mapObject).getSource(\(sourceId.toJSStringLiteral()))"
        return "\(sourceRef).updateData({\(parts.joined(separator: ","))});"
    }
}
