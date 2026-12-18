//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  AddMarker.swift
//  MapTilerSDK
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

package struct AddMarker: MTCommand {
    var marker: MTMarker

    package func toJS() -> JSString {
        let coordinates = marker.coordinates.toLngLat()

        var iconInit = ""
        var iconData = ""
        var popupAttachment = ""
        var markerOptions: [String] = [
            "color: '\(marker.color?.toHex() ?? UIColor.blue.toHex())'",
            "opacity: \(marker.opacity)",
            "opacityWhenCovered: \(marker.opacityWhenCovered)",
            "draggable: \(marker.draggable ?? false)",
            "anchor: '\(marker.anchor.rawValue)'",
            "offset: [\(marker.offset), \(marker.offset)]",
            "scale: \(marker.scale)",
            "subpixelPositioning: \(marker.subpixelPositioning)",
            "rotation: \(marker.rotation)",
            "rotationAlignment: '\(marker.rotationAlignment.rawValue)'",
            "pitchAlignment: '\(marker.pitchAlignment.rawValue)'"
        ]

        if let popup = marker.popup {
            popupAttachment = getPopupAttachment(for: popup)
        }

        let popupString = marker.popup != nil
            ? "window.\(marker.identifier).setPopup(window.\(marker.popup!.identifier))"
            : ""

        if let icon = marker.icon, let encodedImageString = icon.getEncodedString() {
            iconInit = """
            var icon\(marker.identifier) = new Image();
            icon\(marker.identifier).src = 'data:image/png;base64,\(encodedImageString)';
        """

            iconData = "element: icon\(marker.identifier)"
        }

        if !iconData.isEmpty {
            markerOptions.append(iconData)
        }

        let optionsString = markerOptions.joined(separator: ",\n                ")

        return """
            \(popupAttachment)

            \(iconInit)

            window.\(marker.identifier) = new maptilersdk.Marker({
                \(optionsString)
            });

            \(popupString)

            window.\(marker.identifier)
            .setLngLat([\(coordinates.lng), \(coordinates.lat)])
            .addTo(\(MTBridge.mapObject));

            \(markerDragEventHandlers(for: marker))
            """
    }
    private func getPopupAttachment(for popup: MTTextPopup) -> String {
        struct PopupOptions: Codable {
            let offset: Double
            let closeButton: Bool
            let closeOnClick: Bool
            let closeOnMove: Bool
            let focusAfterOpen: Bool
        }

        let options = PopupOptions(
            offset: popup.offset ?? 0,
            closeButton: popup.closeButton,
            closeOnClick: popup.closeOnClick,
            closeOnMove: popup.closeOnMove,
            focusAfterOpen: popup.focusAfterOpen
        )

        let json = options.toJSON() ?? "{}"

        return """
            window.\(popup.identifier) = new maptilersdk.Popup(\(json));

            window.\(popup.identifier)
            .setText(\(popup.text.toJSStringLiteral()))

            // Bridge popup open/close events to Swift for marker-attached popup
            window.postPopupEvent_\(popup.identifier) = (eventName) => {
                window.webkit.messageHandlers.mapHandler.postMessage(
                    JSON.stringify({
                        event: eventName,
                        data: { id: \(popup.identifier.toJSStringLiteral()) }
                    })
                );
            };

            window.\(popup.identifier).on('open', () => window.postPopupEvent_\(popup.identifier)('open'));
            window.\(popup.identifier).on('close', () => window.postPopupEvent_\(popup.identifier)('close'));
        """
    }
}

package func markerDragEventHandlers(for marker: MTMarker) -> String {
    """
        window.postDragEvent_\(marker.identifier) = (eventName) => {
            var markerCoord = window.\(marker.identifier).getLngLat();
            var data = {
                id: \(marker.identifier.toJSStringLiteral()),
                lngLat: markerCoord
            };

            if (eventName === 'dragstart') {
                window.webkit.messageHandlers.mapHandler.postMessage(
                    JSON.stringify({
                        event: 'dragstart',
                        data: data
                    })
                );
            } else if (eventName === 'dragend') {
                window.webkit.messageHandlers.mapHandler.postMessage(
                    JSON.stringify({
                        event: 'dragend',
                        data: data
                    })
                );
            } else {
                window.webkit.messageHandlers.mapHandler.postMessage(
                    JSON.stringify({
                        event: eventName,
                        data: data
                    })
                );
            }
        };

        window.\(marker.identifier).on('drag', () => window.postDragEvent_\(marker.identifier)('drag'));
        window.\(marker.identifier).on('dragstart', () => window.postDragEvent_\(marker.identifier)('dragstart'));
        window.\(marker.identifier).on('dragend', () => window.postDragEvent_\(marker.identifier)('dragend'));

        window.\(marker.identifier).getElement().addEventListener('click', () => {
            window.webkit.messageHandlers.mapHandler.postMessage(
                JSON.stringify({
                    event: 'marker.click',
                    data: { id: \(marker.identifier.toJSStringLiteral()) }
                })
            );
        });
    """
}
