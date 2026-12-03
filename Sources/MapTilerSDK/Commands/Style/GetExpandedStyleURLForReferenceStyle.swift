//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  GetExpandedStyleURLForReferenceStyle.swift
//  MapTilerSDK
//

package struct GetExpandedStyleURLForReferenceStyle: MTValueCommand {
    var referenceStyle: MTMapReferenceStyle

    package func toJS() -> JSString {
        let referenceStyle = referenceStyle.getName()

        return "\(MTBridge.sdkObject).\(MTBridge.styleObject).\(referenceStyle).getExpandedStyleURL();"
    }
}
