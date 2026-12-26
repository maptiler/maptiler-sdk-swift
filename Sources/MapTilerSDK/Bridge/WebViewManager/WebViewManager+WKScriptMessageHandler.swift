//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  WebViewManager+WKScriptMessageHandler.swift
//  MapTilerSDK
//

import WebKit

// Handling of error and event messages from JS
extension WebViewManager: WKScriptMessageHandler {
    package func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        if message.name == Constants.Error.handler {
            handleError(with: message)
        } else if message.name == Constants.Map.handler {
            handleEvent(with: message)
        } else if message.name == Constants.Module.handler {
            handleModuleEvent(with: message)
        }
    }

    private func handleModuleEvent(with message: WKScriptMessage) {
        guard let json = message.body as? String,
            let data = json.data(using: .utf8),
            let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let moduleId = dict[Constants.Module.id] as? String,
            let event = dict[Constants.Module.event] as? String else {
            return
        }

        let payload = dict[Constants.Module.data] as? [String: Any]
        eventProcessor?.registerModuleEvent(event, for: moduleId, with: payload)
    }

    private func handleError(with message: WKScriptMessage) {
        // Map errors arrive as a JSON string; window.onerror and WebGL context loss post an object.
        let dict: [String: Any]?
        if let json = message.body as? String, let data = json.data(using: .utf8) {
            dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        } else {
            dict = message.body as? [String: Any]
        }

        if let error = dict?[Constants.Error.error] as? [String: Any] {
            let errorMessage = error[Constants.Error.message] as? String ?? Constants.Error.unknown
            MTLogger.log("Map error: \(errorMessage)", type: .error)
            handleInvalidAPIKey(error: error)
        } else if let error = dict?[Constants.Error.error] as? String {
            handleContextFailure(message: error)
        } else if let msg = dict?[Constants.Error.message] as? String {
            if !handleContextFailure(message: msg) {
                MTLogger.log("JavaScript error: \(msg)", type: .error)
            }
        } else if let error = message.body as? String {
            handleContextFailure(message: error)
        }
    }

    // MapTiler API responds with 401/403 when the API key is invalid or not authorized.
    private func handleInvalidAPIKey(error: [String: Any]) {
        guard let status = error[Constants.Error.status] as? Int, status == 401 || status == 403,
            let url = error[Constants.Error.url] as? String,
            let host = URL(string: url)?.host, host.hasPrefix("api.maptiler.") else {
            return
        }

        eventProcessor?.registerInvalidAPIKey()
    }

    @discardableResult
    private func handleContextFailure(message: String) -> Bool {
        guard message == "webglcontextlost" else { return false }

        MTLogger.log("Context lost, consider calling reload on MTMapView", type: .criticalError)
        return true
    }

    private func handleEvent(with message: WKScriptMessage) {
        if let json = message.body as? String,
            let data = json.data(using: .utf8),
            let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let event = dict[Constants.Map.event] as? String {
            if let payload = dict[Constants.Map.data] as? [String: Any],
                JSONSerialization.isValidJSONObject(payload),
                let jsonData = try? JSONSerialization.data(withJSONObject: payload) {
                let decoder = JSONDecoder()
                if let eventData = try? decoder.decode(MTData.self, from: jsonData) {
                    eventProcessor?.registerEvent(MTEvent(rawValue: event), with: eventData)
                    return
                }
            }
            eventProcessor?.registerEvent(MTEvent(rawValue: event))
        }
    }
}
