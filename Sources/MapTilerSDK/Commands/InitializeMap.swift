//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  InitializeMap.swift
//  MapTilerSDK
//

package struct InitializeMap: MTCommand {
    var apiKey: String
    var options: MTMapOptions?
    var referenceStyle: MTMapReferenceStyle
    var styleVariant: MTMapStyleVariant?
    var shouldEnableSessionLogic: Bool
    var useEuEndpoints: Bool = false

    package func toJS() -> JSString {
        let referenceStyleName = referenceStyle.getName()

        var styleString = ""

        if referenceStyle.isCustom() {
            styleString = referenceStyleName.toJSStringLiteral()
        } else {
            let style = (
                styleVariant != nil
            ) ? "\(referenceStyleName).\(styleVariant!.rawValue.uppercased())" : referenceStyleName

            styleString = "\(MTBridge.sdkObject).\(MTBridge.styleObject).\(style)"
        }

        var optionsString: JSString = options?.toJSON() ?? ""

        // Replace language string to match maptilersdk specific language format
        if case .special = options?.language {
            let patternToReplace = #"("language":\s*)"([^"]*)""#
            optionsString = optionsString.replacingOccurrences(
                of: patternToReplace,
                with: #"$1$2"#,
                options: .regularExpression
            )
        }

        let key = apiKey.toJSStringLiteral()

        return """
        initializeMap(\(key), \(styleString), \(optionsString), \(shouldEnableSessionLogic), \(useEuEndpoints));
        if (typeof map !== 'undefined' && map.telemetry) {
            map.telemetry.registerModule('maptiler-sdk-ios', '\(MTConfig.version)');
        }
        """
    }
}
