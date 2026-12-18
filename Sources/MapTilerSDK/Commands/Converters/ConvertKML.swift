//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  ConvertKML.swift
//  MapTilerSDK
//

import Foundation

package struct ConvertKML: MTValueCommand {
    var kmlString: String

    package func toJS() -> JSString {
        return """
        (() => {
            const res = \(MTBridge.sdkObject).kml(\(kmlString.toJSStringLiteral()));
            return JSON.stringify(res);
        })();
        """
    }
}
