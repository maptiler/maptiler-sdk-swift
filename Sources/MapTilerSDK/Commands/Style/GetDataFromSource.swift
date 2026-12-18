//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  GetDataFromSource.swift
//  MapTilerSDK
//

import Foundation

package struct GetDataFromSource: MTValueCommand {
    var sourceId: String

    package func toJS() -> JSString {
        return "JSON.stringify(await \(MTBridge.mapObject).getSource(\(sourceId.toJSStringLiteral())).getData());"
    }
}
