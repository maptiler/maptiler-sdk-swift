//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTBridge.swift
//  MapTilerSDK
//

import Foundation

// Class responsible for bridging external implementations and Swift code
// It uses abstract executor as mediator object allowing outside executor implementations
@MainActor
package final class MTBridge {
    var executor: MTCommandExecutable?

    nonisolated static let mapObject: JSString = "map"
    nonisolated static let sdkObject: JSString = "maptilersdk"
    nonisolated static let styleObject: JSString = "MapStyle"

    init(executor: MTCommandExecutable) {
        self.executor = executor
    }

    func execute(_ command: MTCommand) async throws -> MTBridgeReturnType {
        guard let executor = executor else {
            throw MTError.bridgeNotLoaded
        }
        return try await executor.execute(command)
    }
}
