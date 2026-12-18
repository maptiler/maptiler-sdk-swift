//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  RemoveMarker.swift
//  MapTilerSDK
//

package struct RemoveMarker: MTCommand {
    var marker: MTMarker

    package func toJS() -> JSString {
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

        return """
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
    }
}
