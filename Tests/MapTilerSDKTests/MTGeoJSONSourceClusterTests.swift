//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Testing
@testable import MapTilerSDK
import Foundation
import CoreLocation
import UIKit

@Suite(.serialized)
struct MTGeoJSONSourceClusterTests {
    @MainActor
    @Test func geoJSONSource_getClusterExpansionZoom_shouldDispatchCommand() async throws {
        let executor = MockExecutor(result: .double(12.0))
        let mapView = MTMapView(frame: .zero)
        mapView.bridge?.executor = executor

        let source = MTGeoJSONSource(identifier: "cluster-source", jsonString: "{}")
        
        let zoom = try await source.getClusterExpansionZoom(clusterId: 42, in: mapView)
        #expect(zoom == 12)
        
        let command = executor.lastCommand as? GetClusterExpansionZoom
        #expect(command?.sourceId == "cluster-source")
        #expect(command?.clusterId == 42)
        #expect(command?.toJS() == "await \(MTBridge.mapObject).getSource(\"cluster-source\").getClusterExpansionZoom(42);")
        
        let completionResult = await withCheckedContinuation { continuation in
            source.getClusterExpansionZoom(clusterId: 42, in: mapView) { outcome in
                continuation.resume(returning: outcome)
            }
        }
        
        switch completionResult {
        case .success(let z):
            #expect(z == 12)
        case .failure(let error):
            Issue.record("Expected getClusterExpansionZoom to succeed, but failed with \(error)")
        }
    }

    @MainActor
    @Test func geoJSONSource_getClusterChildren_shouldDispatchCommand() async throws {
        let executor = MockExecutor(result: .string("[\"feature1\"]"))
        let mapView = MTMapView(frame: .zero)
        mapView.bridge?.executor = executor

        let source = MTGeoJSONSource(identifier: "cluster-source", jsonString: "{}")
        
        let children = try await source.getClusterChildren(clusterId: 42, in: mapView)
        #expect(children == "[\"feature1\"]")
        
        let command = executor.lastCommand as? GetClusterChildren
        #expect(command?.sourceId == "cluster-source")
        #expect(command?.clusterId == 42)
        #expect(command?.toJS() == "JSON.stringify(await \(MTBridge.mapObject).getSource(\"cluster-source\").getClusterChildren(42));")
    }

    @MainActor
    @Test func geoJSONSource_getClusterLeaves_shouldDispatchCommand() async throws {
        let executor = MockExecutor(result: .string("[\"feature1\", \"feature2\"]"))
        let mapView = MTMapView(frame: .zero)
        mapView.bridge?.executor = executor

        let source = MTGeoJSONSource(identifier: "cluster-source", jsonString: "{}")
        
        let leaves = try await source.getClusterLeaves(clusterId: 42, limit: 10, offset: 5, in: mapView)
        #expect(leaves == "[\"feature1\", \"feature2\"]")
        
        let command = executor.lastCommand as? GetClusterLeaves
        #expect(command?.sourceId == "cluster-source")
        #expect(command?.clusterId == 42)
        #expect(command?.limit == 10)
        #expect(command?.offset == 5)
        #expect(command?.toJS() == "JSON.stringify(await \(MTBridge.mapObject).getSource(\"cluster-source\").getClusterLeaves(42, 10, 5));")
    }

    @MainActor
    @Test func geoJSONSource_setClusterOptions_shouldDispatchCommand() async throws {
        let executor = MockExecutor(result: .null)
        let mapView = MTMapView(frame: .zero)
        mapView.bridge?.executor = executor

        let source = MTGeoJSONSource(identifier: "cluster-source", jsonString: "{}")
        
        await source.setClusterOptions(isCluster: true, clusterMaxZoom: 14.0, clusterRadius: 50.0, in: mapView)
        
        let command = executor.lastCommand as? SetClusterOptions
        #expect(command?.sourceId == "cluster-source")
        #expect(command?.isCluster == true)
        #expect(command?.clusterMaxZoom == 14.0)
        #expect(command?.clusterRadius == 50.0)
        let js = command?.toJS()
        #expect(js?.contains("setClusterOptions") == true)
    }
}

private final class MockExecutor: MTCommandExecutable {
    var lastCommand: (any MTCommand)?
    var result: MTBridgeReturnType

    init(result: MTBridgeReturnType = .null) {
        self.result = result
    }

    func execute(_ command: MTCommand) async throws -> MTBridgeReturnType {
        lastCommand = command
        return result
    }
}
