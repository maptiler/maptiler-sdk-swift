//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  WebViewManager.swift
//  MapTilerSDK
//

import WebKit

@MainActor
protocol WebViewManagerDelegate: AnyObject {
    func webViewManager(_ manager: WebViewManager, didFinishNavigation navigation: WKNavigation)
    func webViewManagerWebContentProcessDidTerminate(_ manager: WebViewManager)
}

// Class responsible for initializing webview for JS bridging
@MainActor
package final class WebViewManager: NSObject {
    private var webView: WKWebView?
    package var eventProcessor: EventProcessor?

    weak var delegate: WebViewManagerDelegate?

    init(eventProcessor: EventProcessor) {
        self.eventProcessor = eventProcessor
    }

    func getAttachableWebView(frame: CGRect) -> WKWebView? {
        initWebView(frame: frame)

        return webView
    }

    func cleanUp() {
        if let controller = webView?.configuration.userContentController {
            controller.removeAllScriptMessageHandlers()
            controller.removeAllUserScripts()
        }
        webView?.navigationDelegate = nil
        webView?.loadHTMLString("", baseURL: nil)
        webView?.removeFromSuperview()
        webView = nil
        eventProcessor = nil
    }

    private func initWebView(frame: CGRect) {
        if let path =
            Bundle.module.path(
                forResource: Constants.JSResources.mapTilerMap,
                ofType: Constants.JSResources.htmlExtension) {
            let url = URL(fileURLWithPath: path)
            let request = URLRequest(url: url)

            let configuration = WKWebViewConfiguration()
            configuration.applicationNameForUserAgent = MTConfig.customUserAgent
            configuration.userContentController = makeUserContentController()
            configuration.allowsInlineMediaPlayback = true

            webView = WKWebView(frame: frame, configuration: configuration)
            webView?.navigationDelegate = self
            webView?.scrollView.contentInsetAdjustmentBehavior = .never
            enableWebInspectorIfDebugging()

            webView?.load(request)
        }
    }

    // With a debug log level, the map page can be inspected in Safari (Develop menu) to see its JS console.
    // Only in debug builds: the inspector shows the API key, so release builds must never allow it.
    private func enableWebInspectorIfDebugging() {
        #if DEBUG
        guard #available(iOS 16.4, *) else { return }

        Task { [weak self] in
            guard case .debug = await MTConfig.shared.logLevel else { return }
            self?.webView?.isInspectable = true
        }
        #endif
    }

    private func makeUserContentController() -> WKUserContentController {
        let controller: WKUserContentController = WKUserContentController()

        let errorLoggingScript =
            WKUserScript(
                source: Constants.errorLoggingScript,
                injectionTime: .atDocumentStart,
                forMainFrameOnly: true
            )
        controller.addUserScript(errorLoggingScript)

        controller.addUserScript(getDisableCalloutsScript())

        let proxy = WeakScriptMessageHandlerProxy(self)
        if #available(iOS 14.0, *) {
            controller.add(proxy, contentWorld: .page, name: Constants.Error.handler)
            controller.add(proxy, contentWorld: .page, name: Constants.Map.handler)
            controller.add(proxy, contentWorld: .page, name: Constants.Module.handler)
        } else {
            controller.add(proxy, name: Constants.Error.handler)
            controller.add(proxy, name: Constants.Map.handler)
            controller.add(proxy, name: Constants.Module.handler)
        }

        return controller
    }

    private func getDisableCalloutsScript() -> WKUserScript {
        // swiftlint:disable line_length
        let disableCalloutsScript = """
        var style = document.createElement('style'); \
            style.type = 'text/css'; \
            style.innerText = '*:not(input):not(textarea) { -webkit-user-select: none; -webkit-touch-callout: none; }'; \
            var head = document.getElementsByTagName('head')[0];\
            head.appendChild(style);
        """
        // swiftlint:enable line_length

        return WKUserScript(source: disableCalloutsScript, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
    }
}

// MARK: - WeakScriptMessageHandlerProxy
@MainActor
private final class WeakScriptMessageHandlerProxy: NSObject, WKScriptMessageHandler {
    private weak var handler: WKScriptMessageHandler?

    init(_ handler: WKScriptMessageHandler) {
        self.handler = handler
    }

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        handler?.userContentController(userContentController, didReceive: message)
    }
}

// MARK: - WKNavigationDelegate Implementation
extension WebViewManager: WKNavigationDelegate {
    package func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        delegate?.webViewManager(self, didFinishNavigation: navigation)
    }

    // The web content process was killed (usually by the OS under memory pressure),
    // leaving the web view blank. The web view itself stays usable and can be reloaded.
    package func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        delegate?.webViewManagerWebContentProcessDidTerminate(self)
    }
}

// MARK: - Constants
extension WebViewManager {
    enum Constants {
        enum Error {
            static let handler = "errorHandler"
            static let message = "message"
            static let error = "error"
            static let status = "status"
            static let url = "url"
            static let unknown = "Unknown Error"
        }

        enum Map {
            static let handler = "mapHandler"
            static let event = "event"
            static let data = "data"
        }

        enum Module {
            static let handler = "moduleHandler"
            static let id = "moduleId"
            static let event = "event"
            static let data = "data"
        }

        enum JSResources {
            static let mapTilerMap = "MapTilerMap"
            static let mapTilerSDK = "maptiler-sdk.umd.min"
            static let mapTilerStyleSheet = "maptiler-sdk"

            static let htmlExtension = "html"
            static let jsExtension = "js"
            static let cssExtension = "css"
        }

        static let errorLoggingScript = """
            window.onerror = function(\(Constants.Error.message)) {
                window.webkit.messageHandlers.errorHandler.postMessage({
                    message: \(Constants.Error.message)
                });
            };
            """
    }
}
