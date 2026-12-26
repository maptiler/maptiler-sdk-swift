//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTOfflineHTTPServer.swift
//  MapTilerSDK
//

import Foundation
import Network

// A lightweight HTTP server for serving offline map assets.
internal final class MTOfflineHTTPServer: @unchecked Sendable {
    // Shared singleton instance.
    internal static let shared = MTOfflineHTTPServer()

    private var listener: NWListener?
    private var _port: NWEndpoint.Port?
    private let queue = DispatchQueue(label: "com.maptiler.offline.server", qos: .userInitiated)
    private let lock = NSLock()
    private let router = MTOfflineRouter()

    private var _isRunning = false

    // A random secret that prefixes every served path. It changes on each start, so other apps and web pages
    // on the device cannot read pack files from the loopback server without knowing the current URLs.
    private var _token = MTOfflineHTTPServer.makeToken()
    public var isRunning: Bool {
        lock.lock(); defer { lock.unlock() }
        return _isRunning
    }

    private static let portInUseRetryCount = 3
    private static let portInUseRetryDelay: UInt64 = 50_000_000 // 50ms

    private init() {}

    private class ContinuationWrapper: @unchecked Sendable {
        private var continuation: CheckedContinuation<NWEndpoint.Port, Error>?
        private let wrapperLock = NSLock()

        init(_ continuation: CheckedContinuation<NWEndpoint.Port, Error>) {
            self.continuation = continuation
        }

        func resume(returning port: NWEndpoint.Port) {
            wrapperLock.lock()
            defer { wrapperLock.unlock() }
            if let cont = continuation {
                cont.resume(returning: port)
                continuation = nil
            }
        }

        func resume(throwing error: Error) {
            wrapperLock.lock()
            defer { wrapperLock.unlock() }
            if let cont = continuation {
                cont.resume(throwing: error)
                continuation = nil
            }
        }
    }

    private func checkIsRunning() -> NWEndpoint.Port? {
        lock.lock()
        defer { lock.unlock() }
        if _isRunning, let p = _port {
            return p
        }
        return nil
    }

    private func setServerState(port: NWEndpoint.Port?, isRunning: Bool, listener: NWListener? = nil) {
        lock.lock()
        defer { lock.unlock() }
        if let port = port {
            self._port = port
        }
        self._isRunning = isRunning
        if let listener = listener {
            self.listener = listener
        }
    }

    // Updates the server state only if the event comes from the active listener,
    // so late events from a stopped or replaced listener don't overwrite it.
    private func setServerState(port: NWEndpoint.Port?, isRunning: Bool, ifCurrent listener: NWListener) {
        lock.lock()
        defer { lock.unlock() }
        guard self.listener === listener else { return }
        if let port = port {
            self._port = port
        }
        self._isRunning = isRunning
    }

    // Starts the server on the specified port.
    // The port number to listen on defaults to 18080.
    // Falls back to any available port if the requested one is already in use.
    internal func start(port: UInt16 = 18080) async throws {
        if checkIsRunning() != nil {
            return
        }

        rotateToken()

        let requestedPort = NWEndpoint.Port(rawValue: port) ?? .any
        let actualPort: NWEndpoint.Port

        do {
            actualPort = try await startListenerRetryingIfInUse(on: requestedPort)
        } catch NWError.posix(.EADDRINUSE) where requestedPort != .any {
            MTLogger.log("Port \(port) is in use, falling back to any available port", type: .info)
            actualPort = try await startListener(on: .any)
        }

        self.setServerState(port: actualPort, isRunning: true)
    }

    // A cancelled listener releases its port asynchronously, so a quick stop/start
    // can briefly see the port as in use. Retry a few times to keep the same port.
    private func startListenerRetryingIfInUse(on port: NWEndpoint.Port) async throws -> NWEndpoint.Port {
        var attempt = 1
        while true {
            do {
                return try await startListener(on: port)
            } catch NWError.posix(.EADDRINUSE) where port != .any && attempt < Self.portInUseRetryCount {
                attempt += 1
                try await Task.sleep(nanoseconds: Self.portInUseRetryDelay)
            }
        }
    }

    // Starts a listener on the given port and waits until it is ready.
    private func startListener(on port: NWEndpoint.Port) async throws -> NWEndpoint.Port {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<NWEndpoint.Port, Error>) in
            let wrapper = ContinuationWrapper(continuation)

            let listener: NWListener
            do {
                listener = try NWListener(using: Self.loopbackParameters(port: port))
            } catch {
                wrapper.resume(throwing: error)
                return
            }

            listener.stateUpdateHandler = { [weak self] state in
                switch state {
                case .ready:
                    let listenerPort = listener.port ?? .any
                    MTLogger.log("Offline server ready on port \(listenerPort.rawValue)", type: .info)
                    self?.setServerState(port: listenerPort, isRunning: true, ifCurrent: listener)
                    wrapper.resume(returning: listenerPort)
                case .failed(let error):
                    MTLogger.log("Offline server failed: \(error)", type: .error)
                    self?.setServerState(port: nil, isRunning: false, ifCurrent: listener)
                    // A failed listener must be cancelled to release its resources.
                    listener.cancel()
                    wrapper.resume(throwing: error)
                case .cancelled:
                    MTLogger.log("Offline server cancelled", type: .info)
                    self?.setServerState(port: nil, isRunning: false, ifCurrent: listener)
                    wrapper.resume(throwing: MTError.offlineServerFailed)
                default:
                    break
                }
            }

            listener.newConnectionHandler = { [weak self] connection in
                self?.handleNewConnection(connection)
            }

            self.setServerState(port: nil, isRunning: false, listener: listener)
            listener.start(queue: queue)
        }
    }

    // TCP parameters that bind the listener to 127.0.0.1 so the server is not reachable from other devices.
    private static func loopbackParameters(port: NWEndpoint.Port) -> NWParameters {
        let parameters = NWParameters.tcp
        parameters.requiredLocalEndpoint = .hostPort(host: .ipv4(.loopback), port: port)
        return parameters
    }

    // Stops the server and cancels all active connections.
    internal func stop() {
        lock.lock()
        listener?.cancel()
        listener = nil
        _port = nil
        _isRunning = false
        lock.unlock()
        MTLogger.log("Offline server stopped", type: .info)
    }

    private func handleStyleJSON(at url: URL, on connection: NWConnection) {
        guard let fileData = try? Data(contentsOf: url),
            let jsonObject = try? JSONSerialization.jsonObject(with: fileData) as? [String: Any] else {
            sendResponse(
                statusCode: 404,
                body: Data("Not Found".utf8),
                mimeType: "text/plain",
                on: connection
            )
            return
        }

        let packID = url.deletingLastPathComponent().lastPathComponent

        var downloadedMaxZoom: Int?
        var isTerrainEnabled = false
        if let manifest = try? MTOfflineStorage.loadManifest(for: packID) {
            downloadedMaxZoom = manifest.metadata.maxZoom
            isTerrainEnabled = manifest.metadata.isTerrainEnabled
        }

        let storedTiles = MTStoredTileRange.scan(
            tilesDirectory: url.deletingLastPathComponent().appendingPathComponent("tiles", isDirectory: true)
        )

        let processor = MTStyleProcessor(baseURL: self.baseURLString(), packName: packID)
        let transformed = processor.transform(
            style: jsonObject,
            maxZoom: downloadedMaxZoom,
            isTerrainEnabled: isTerrainEnabled,
            storedTiles: storedTiles
        )

        if let transformedData = try? JSONSerialization.data(withJSONObject: transformed, options: []) {
            sendResponse(
                statusCode: 200,
                body: transformedData,
                mimeType: "application/json",
                on: connection
            )
        } else {
            sendResponse(
                statusCode: 500,
                body: Data("Internal Server Error".utf8),
                mimeType: "text/plain",
                on: connection
            )
        }
    }
}

// MARK: - HTTP Server Logic
extension MTOfflineHTTPServer {
    // Returns the base URL string for the server, including the secret path prefix.
    internal func baseURLString() -> String {
        lock.lock(); defer { lock.unlock() }
        guard let port = _port else { return "" }
        return "http://127.0.0.1:\(port.rawValue)/\(_token)"
    }

    // Strips the secret prefix from a request target. Returns nil if the prefix is missing or wrong.
    private func routedPath(_ target: String) -> String? {
        lock.lock()
        let prefix = "/\(_token)"
        lock.unlock()

        guard target.hasPrefix(prefix + "/") else { return nil }
        return String(target.dropFirst(prefix.count))
    }

    private func rotateToken() {
        lock.lock()
        defer { lock.unlock() }
        _token = Self.makeToken()
    }

    private static func makeToken() -> String {
        UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
    }

    private func handleNewConnection(_ connection: NWConnection) {
        connection.start(queue: queue)
        receiveData(from: connection, buffer: Data())
    }

    private func receiveData(from connection: NWConnection, buffer: Data) {
        connection.receive(
            minimumIncompleteLength: 1,
            maximumLength: 65536
        ) { [weak self] content, _, isComplete, error in
            guard let self = self else { return }

            if let error = error {
                if case .posix(let code) = error, code == .ECANCELED {
                    // Ignore cancellation
                } else {
                    MTLogger.log("Connection receive error: \(error)", type: .error)
                }
                connection.cancel()
                return
            }

            var currentBuffer = buffer
            if let data = content, !data.isEmpty {
                currentBuffer.append(data)
            }

            // Check if we have received the full HTTP headers
            if let range = currentBuffer.range(of: Data("\r\n\r\n".utf8)) {
                let headerData = currentBuffer.prefix(upTo: range.lowerBound)
                self.processData(headerData, on: connection)
            } else if isComplete {
                connection.cancel()
            } else {
                // Continue reading from the socket until we get the full headers
                self.receiveData(from: connection, buffer: currentBuffer)
            }
        }
    }

    private func processData(_ data: Data, on connection: NWConnection) {
        // Simple manual HTTP parser
        guard let requestString = String(data: data, encoding: .utf8) else {
            connection.cancel()
            return
        }

        let lines = requestString.components(separatedBy: "\r\n")
        guard let firstLine = lines.first else {
            connection.cancel()
            return
        }

        let parts = firstLine.components(separatedBy: " ")
        guard parts.count >= 2 else {
            connection.cancel()
            return
        }

        let method = parts[0]

        // The path is percent-decoded per component by the router, so encoded separators cannot change its structure.
        guard let path = routedPath(parts[1]) else {
            sendResponse(statusCode: 404, body: Data("Not Found".utf8), mimeType: "text/plain", on: connection)
            return
        }

        MTLogger.log("Offline server \(method) \(path)", type: .info)

        if method == "GET" {
            handleGetRequest(path: path, on: connection)
        } else {
            sendResponse(
                statusCode: 405,
                body: Data("Method Not Allowed".utf8),
                mimeType: "text/plain",
                on: connection
            )
        }
    }

    private func handleGetRequest(path: String, on connection: NWConnection) {
        if path == "/health" || path == "/health/" {
            sendResponse(
                statusCode: 200,
                body: Data("OK".utf8),
                mimeType: "text/plain",
                on: connection
            )
        } else if let resolved = router.resolve(path: path) {
            // Dynamically transform style.json to inject the correct baseURL with the current port
            if resolved.url.lastPathComponent == "style.json" {
                handleStyleJSON(at: resolved.url, on: connection)
                return
            }

            if let fileData = try? Data(contentsOf: resolved.url) {
                sendResponse(statusCode: 200, body: fileData, mimeType: resolved.mimeType, on: connection)
            } else {
                sendResponse(
                    statusCode: 404,
                    body: Data("Not Found".utf8),
                    mimeType: "text/plain",
                    on: connection
                )
            }
        } else if router.isGlyphRequest(path: path) {
            sendResponse(statusCode: 200, body: Data(), mimeType: "application/x-protobuf", on: connection)
        } else {
            sendResponse(
                statusCode: 404,
                body: Data("Not Found".utf8),
                mimeType: "text/plain",
                on: connection
            )
        }
    }

    private func sendResponse(statusCode: Int, body: Data, mimeType: String, on connection: NWConnection) {
        let statusText = self.statusText(for: statusCode)

        var headerString = ""
        headerString += "HTTP/1.1 \(statusCode) \(statusText)\r\n"
        headerString += "Content-Type: \(mimeType)\r\n"
        headerString += "Content-Length: \(body.count)\r\n"
        headerString += "Access-Control-Allow-Origin: *\r\n"
        headerString += "Connection: close\r\n"
        headerString += "\r\n"

        var responseData = headerString.data(using: .utf8) ?? Data()
        responseData.append(body)

        connection.send(content: responseData, completion: .contentProcessed { error in
            if let error = error {
                MTLogger.log("Send error: \(error)", type: .error)
            }
            connection.cancel()
        })
    }

    private func statusText(for statusCode: Int) -> String {
        switch statusCode {
        case 200: return "OK"
        case 404: return "Not Found"
        case 405: return "Method Not Allowed"
        default: return "Internal Server Error"
        }
    }
}
