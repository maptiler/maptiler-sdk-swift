//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  SetUrlToSource.swift
//  MapTilerSDK
//

import Foundation

package struct SetUrlToSource: MTCommand {
    var url: URL
    var source: MTSource

    package func toJS() -> JSString {
        let sourceRef = "\(MTBridge.mapObject).getSource(\(source.identifier.toJSStringLiteral()))"
        return "\(sourceRef).setUrl(\(url.absoluteString.toJSStringLiteral()));"
    }
}
