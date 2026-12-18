//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  AddLogoControl.swift
//  MapTilerSDK
//

import Foundation

package struct AddLogoControl: MTCommand {
    var id: String
    var name: String
    var url: URL
    var linkURL: URL
    var position: MTMapCorner

    package func toJS() -> JSString {
        let addLogoCommand = """
            window[\(id.toJSStringLiteral())] = new \(MTBridge.sdkObject).MaptilerLogoControl({
                logoURL: \(url.absoluteString.toJSStringLiteral()),
                linkURL: \(linkURL.absoluteString.toJSStringLiteral())
            });
            \(MTBridge.mapObject).addControl(window[\(id.toJSStringLiteral())], '\(position.rawValue)');
            """

        return addLogoCommand
    }
}
