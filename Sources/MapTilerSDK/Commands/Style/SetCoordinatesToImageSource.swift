//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  SetCoordinatesToImageSource.swift
//  MapTilerSDK
//

import Foundation

package struct SetCoordinatesToImageSource: MTCommand {
    var source: MTSource
    var coordinates: [[Double]]

    package func toJS() -> JSString {
        let sourceRef = "\(MTBridge.mapObject).getSource(\(source.identifier.toJSStringLiteral()))"
        return "\(sourceRef).setCoordinates(\(coordinates));"
    }
}
