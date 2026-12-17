//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  ConvertGPX.swift
//  MapTilerSDK
//

import Foundation

package struct ConvertGPX: MTValueCommand {
    var gpxString: String

    package func toJS() -> JSString {
        return """
        (() => {
            const res = \(MTBridge.sdkObject).gpx(\(gpxString.toJSStringLiteral()));
            return JSON.stringify(res);
        })();
        """
    }
}
