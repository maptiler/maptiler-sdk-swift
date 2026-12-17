//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  RemoveMarkers.swift
//  MapTilerSDK
//

package struct RemoveMarkers: MTCommand {
    var markers: [MTMarker]

    package func toJS() -> JSString {
        var jsString = ""

        for marker in markers {
            var popupCleanup = ""
            if let popup = marker.popup {
                popupCleanup = """
                    if (window[\(popup.identifier.toJSStringLiteral())]) {
                        try { window[\(popup.identifier.toJSStringLiteral())].remove(); } catch (e) {}
                        delete window['postPopupEvent_\(popup.identifier)'];
                        delete window[\(popup.identifier.toJSStringLiteral())];
                    }
                """
            }

            let block = """
            (() => {
                if (window[\(marker.identifier.toJSStringLiteral())]) {
                    try { window[\(marker.identifier.toJSStringLiteral())].remove(); } catch (e) {}
                    delete window['postDragEvent_\(marker.identifier)'];
                    delete window[\(marker.identifier.toJSStringLiteral())];
                }
                \(popupCleanup)
                return "";
            })();
            """

            jsString.append("\n")
            jsString.append(block)
        }

        return jsString
    }
}
