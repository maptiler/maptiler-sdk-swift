//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  SeekVideoSource.swift
//  MapTilerSDK
//

import Foundation

package struct SeekVideoSource: MTCommand {
    var source: MTSource
    var seconds: Double

    package func toJS() -> JSString {
        return """
        (function(){
            const src = \(MTBridge.mapObject).getSource(\(source.identifier.toJSStringLiteral()));
            if (src && typeof src.seek === 'function') {
                src.seek(\(seconds));
            }
        })();
        """
    }
}
