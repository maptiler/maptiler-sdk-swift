//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  AddPopup.swift
//  MapTilerSDK
//

package struct AddTextPopup: MTCommand {
    var popup: MTTextPopup

    package func toJS() -> JSString {
        struct Options: Encodable {
            let offset: Double
            let maxWidth: Double?
            let anchor: MTAnchor?
            let closeButton: Bool
            let closeOnClick: Bool
            let closeOnMove: Bool
            let focusAfterOpen: Bool

            enum CodingKeys: String, CodingKey {
                case offset
                case maxWidth
                case anchor
                case closeButton
                case closeOnClick
                case closeOnMove
                case focusAfterOpen
            }

            func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(offset, forKey: .offset)
                try container.encode(closeButton, forKey: .closeButton)
                try container.encode(closeOnClick, forKey: .closeOnClick)
                try container.encode(closeOnMove, forKey: .closeOnMove)
                try container.encode(focusAfterOpen, forKey: .focusAfterOpen)

                if let maxWidth {
                    try container.encode(maxWidth, forKey: .maxWidth)
                }

                if let anchor {
                    try container.encode(anchor, forKey: .anchor)
                }
            }
        }

        let options = Options(
            offset: popup.offset ?? 0,
            maxWidth: popup.maxWidth,
            anchor: popup.anchor,
            closeButton: popup.closeButton,
            closeOnClick: popup.closeOnClick,
            closeOnMove: popup.closeOnMove,
            focusAfterOpen: popup.focusAfterOpen
        )
        let optionsString = options.toJSON() ?? "{}"
        let coordinates = popup.coordinates.toLngLat()

        return """
            window.\(popup.identifier) = new maptilersdk.Popup(\(optionsString));

            window.\(popup.identifier)
            .setLngLat([\(coordinates.lng), \(coordinates.lat)])
            .setText(\(popup.text.toJSStringLiteral()))
            .addTo(\(MTBridge.mapObject));

            // Bridge popup open/close events to Swift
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
