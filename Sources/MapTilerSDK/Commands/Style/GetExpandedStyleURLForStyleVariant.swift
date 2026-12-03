//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  GetExpandedStyleURLForStyleVariant.swift
//  MapTilerSDK
//

package struct GetExpandedStyleURLForStyleVariant: MTValueCommand {
    var styleVariant: MTMapStyleVariant

    package func toJS() -> JSString {
        let styleVariant = styleVariant.rawValue.uppercased()

        return "\(MTBridge.sdkObject).\(MTBridge.styleObject).\(styleVariant).getExpandedStyleURL();"
    }
}
