//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  RemoveSprite.swift
//  MapTilerSDK
//

import Foundation

package struct RemoveSprite: MTCommand {
    let id: String

    package func toJS() -> JSString {
        return "\(MTBridge.mapObject).removeSprite(\(id.toJSStringLiteral()));"
    }
}
