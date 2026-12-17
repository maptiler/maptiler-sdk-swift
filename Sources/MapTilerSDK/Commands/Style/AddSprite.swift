//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  AddSprite.swift
//  MapTilerSDK
//

import Foundation

package struct AddSprite: MTCommand {
    let id: String
    let url: URL

    package func toJS() -> JSString {
        return "\(MTBridge.mapObject).addSprite(\(id.toJSStringLiteral()), \(url.absoluteString.toJSStringLiteral()));"
    }
}
