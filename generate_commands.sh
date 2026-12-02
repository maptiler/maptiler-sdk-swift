#!/bin/bash

# Commands
PROPS=("Description" "FullName" "ImageURL" "ExpandedStyleURL" "Type")
JS_PROPS=("getDescription" "getFullName" "getImageURL" "getExpandedStyleURL" "getType")

for i in "${!PROPS[@]}"; do
    PROP="${PROPS[$i]}"
    JS_PROP="${JS_PROPS[$i]}"
    
    # Reference Style
    cat << SWIFT > "Sources/MapTilerSDK/Commands/Style/Get${PROP}ForReferenceStyle.swift"
//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  Get${PROP}ForReferenceStyle.swift
//  MapTilerSDK
//

package struct Get${PROP}ForReferenceStyle: MTValueCommand {
    var referenceStyle: MTMapReferenceStyle

    package func toJS() -> JSString {
        let referenceStyle = referenceStyle.getName()

        return "\(MTBridge.sdkObject).\(MTBridge.styleObject).\(referenceStyle).${JS_PROP}();"
    }
}
SWIFT

    # Style Variant
    cat << SWIFT > "Sources/MapTilerSDK/Commands/Style/Get${PROP}ForStyleVariant.swift"
//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  Get${PROP}ForStyleVariant.swift
//  MapTilerSDK
//

package struct Get${PROP}ForStyleVariant: MTValueCommand {
    var styleVariant: MTMapStyleVariant

    package func toJS() -> JSString {
        let styleVariant = styleVariant.rawValue.uppercased()

        return "\(MTBridge.sdkObject).\(MTBridge.styleObject).\(styleVariant).${JS_PROP}();"
    }
}
SWIFT
done
