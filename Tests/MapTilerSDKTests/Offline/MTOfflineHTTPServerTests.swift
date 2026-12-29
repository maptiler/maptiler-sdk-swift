//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Testing
import Foundation
@testable import MapTilerSDK

@Suite(.serialized)
struct MTOfflineHTTPServerTests {
    
    @Test func serverLifecycle() async throws {
        let server = MTOfflineHTTPServer.shared
        
        // Ensure it's stopped before starting
        server.stop()
        
        // Start server
        try await server.start(port: 18081)
        #expect(server.isRunning)
        // Served paths are prefixed with a random secret.
        let baseURL = server.baseURLString()
        #expect(baseURL.hasPrefix("http://127.0.0.1:18081/"))
        #expect(baseURL.count > "http://127.0.0.1:18081/".count)
        
        // Stop server
        server.stop()
        #expect(!server.isRunning)
        #expect(server.baseURLString() == "")
    }
    
    @Test func healthCheck() async throws {
        let server = MTOfflineHTTPServer.shared
        
        // Ensure it's stopped before starting
        server.stop()
        
        try await server.start(port: 18082)
        defer { server.stop() }
        
        let url = URL(string: "\(server.baseURLString())/health")!
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            Issue.record("Response is not HTTPURLResponse")
            return
        }
        
        #expect(httpResponse.statusCode == 200)
        #expect(String(data: data, encoding: .utf8) == "OK")
    }
    
    @Test func notFound() async throws {
        let server = MTOfflineHTTPServer.shared
        
        // Ensure it's stopped before starting
        server.stop()
        
        try await server.start(port: 18083)
        defer { server.stop() }
        
        let url = URL(string: "\(server.baseURLString())/unknown")!
        
        let (_, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            Issue.record("Response is not HTTPURLResponse")
            return
        }
        
        #expect(httpResponse.statusCode == 404)
    }

    @Test func restartServer() async throws {
        let server = MTOfflineHTTPServer.shared
        
        // Ensure it's stopped before starting
        server.stop()
        
        try await server.start(port: 18084)
        #expect(server.isRunning)
        server.stop()
        #expect(!server.isRunning)
        
        // Wait a bit for the port to be released by the OS
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5s
        
        try await server.start(port: 18084)
        #expect(server.isRunning)
        server.stop()
        #expect(!server.isRunning)
    }

    @Test func rejectsNonLoopbackConnections() async throws {
        guard let lanAddress = Self.nonLoopbackIPv4Address() else {
            return
        }

        let server = MTOfflineHTTPServer.shared

        // Ensure it's stopped before starting
        server.stop()

        try await server.start(port: 18085)
        defer { server.stop() }

        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 2
        let session = URLSession(configuration: configuration)

        let url = URL(string: "http://\(lanAddress):18085/health")!

        await #expect(throws: (any Error).self) {
            _ = try await session.data(from: url)
        }
    }

    @Test func fallsBackWhenLoopbackPortIsInUse() async throws {
        let port: UInt16 = 18086
        let blocker = try #require(Self.occupyPort(port, address: "127.0.0.1"))
        defer { close(blocker) }

        let server = MTOfflineHTTPServer.shared

        // Ensure it's stopped before starting
        server.stop()

        try await server.start(port: port)
        defer { server.stop() }

        #expect(server.isRunning)
        #expect(server.baseURLString().hasPrefix("http://127.0.0.1:"))
        #expect(!server.baseURLString().hasPrefix("http://127.0.0.1:\(port)/"))

        let url = URL(string: "\(server.baseURLString())/health")!
        let (data, _) = try await URLSession.shared.data(from: url)
        #expect(String(data: data, encoding: .utf8) == "OK")
    }

    @Test func servesWhenWildcardPortIsInUse() async throws {
        let port: UInt16 = 18087
        let blocker = try #require(Self.occupyPort(port, address: "0.0.0.0"))
        defer { close(blocker) }

        let server = MTOfflineHTTPServer.shared

        // Ensure it's stopped before starting
        server.stop()

        try await server.start(port: port)
        defer { server.stop() }

        #expect(server.isRunning)

        let url = URL(string: "\(server.baseURLString())/health")!
        let (data, _) = try await URLSession.shared.data(from: url)
        #expect(String(data: data, encoding: .utf8) == "OK")
    }

    @Test func restartWithoutDelay() async throws {
        let server = MTOfflineHTTPServer.shared

        // Ensure it's stopped before starting
        server.stop()

        for _ in 0..<5 {
            try await server.start(port: 18088)
            #expect(server.isRunning)
            #expect(server.baseURLString().hasPrefix("http://127.0.0.1:18088/"))
            server.stop()
            #expect(!server.isRunning)
        }

        try await server.start(port: 18088)
        defer { server.stop() }

        // Give late events from the previous listeners a chance to arrive
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2s
        #expect(server.isRunning)

        let url = URL(string: "\(server.baseURLString())/health")!
        let (data, _) = try await URLSession.shared.data(from: url)
        #expect(String(data: data, encoding: .utf8) == "OK")
    }

    @Test func rejectsRequestsWithoutSecretPrefix() async throws {
        let server = MTOfflineHTTPServer.shared
        server.stop()

        try await server.start(port: 18089)
        defer { server.stop() }

        for path in ["/health", "/offline/pack/style.json", "/wrong-token/health"] {
            let url = URL(string: "http://127.0.0.1:18089\(path)")!
            let (_, response) = try await URLSession.shared.data(from: url)
            #expect((response as? HTTPURLResponse)?.statusCode == 404, "\(path) must not be served")
        }

        let url = URL(string: "\(server.baseURLString())/health")!
        let (_, response) = try await URLSession.shared.data(from: url)
        #expect((response as? HTTPURLResponse)?.statusCode == 200)
    }

    @Test func secretPrefixStaysTheSameOnRestart() async throws {
        let server = MTOfflineHTTPServer.shared
        server.stop()

        try await server.start(port: 18090)
        let first = URL(string: server.baseURLString())?.path
        server.stop()

        // Maps already showing a pack keep their URLs, so they still load tiles after a restart.
        try await server.start(port: 18090)
        defer { server.stop() }
        #expect(first?.isEmpty == false)
        #expect(URL(string: server.baseURLString())?.path == first)
    }

    // Binds and listens on the given IPv4 address and port, returning the socket descriptor.
    private static func occupyPort(_ port: UInt16, address: String) -> Int32? {
        let descriptor = socket(AF_INET, SOCK_STREAM, 0)
        guard descriptor >= 0 else { return nil }

        var reuse: Int32 = 1
        setsockopt(descriptor, SOL_SOCKET, SO_REUSEADDR, &reuse, socklen_t(MemoryLayout<Int32>.size))

        var addr = sockaddr_in()
        addr.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port = port.bigEndian
        addr.sin_addr.s_addr = inet_addr(address)

        let bindResult = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(descriptor, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        guard bindResult == 0, listen(descriptor, 5) == 0 else {
            close(descriptor)
            return nil
        }
        return descriptor
    }

    private static func nonLoopbackIPv4Address() -> String? {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }

        for pointer in sequence(first: first, next: { $0.pointee.ifa_next }) {
            let interface = pointer.pointee
            guard let addr = interface.ifa_addr,
                  addr.pointee.sa_family == UInt8(AF_INET),
                  (Int32(interface.ifa_flags) & IFF_LOOPBACK) == 0,
                  (Int32(interface.ifa_flags) & IFF_UP) != 0 else {
                continue
            }

            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            if getnameinfo(addr, socklen_t(addr.pointee.sa_len), &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST) == 0 {
                return String(cString: host)
            }
        }
        return nil
    }
}
