//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  SetSprite.swift
//  MapTilerSDK
//

import Foundation

package struct SetSprite: MTCommand {
    let url: URL

    package func toJS() -> JSString {
        return "\(MTBridge.mapObject).setSprite(\(url.absoluteString.toJSStringLiteral()));"
    }
}
