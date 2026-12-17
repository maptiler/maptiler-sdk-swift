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
struct MTGeoJSONSourceDataTests {
    @MainActor
    @Test func geoJSONSource_setData_string_shouldDispatchCommand() async throws {
        let executor = MockExecutor(result: .null)
        let mapView = MTMapView(frame: .zero)
        mapView.bridge?.executor = executor

        let source = MTGeoJSONSource(identifier: "data-source", jsonString: "{}")
        let geoJSONStr = "{\"type\":\"Feature\"}"
        
        await source.setData(geoJSON: geoJSONStr, in: mapView)
        
        let command = executor.lastCommand as? SetGeoJSONDataToSource
        #expect(command?.sourceId == "data-source")
        #expect(command?.geoJSON == geoJSONStr)
        
        let base64 = Data(geoJSONStr.utf8).base64EncodedString()
        #expect(command?.toJS() == "\(MTBridge.mapObject).getSource(\"data-source\").setData(JSON.parse(atob('\(base64)')));")
    }

    @MainActor
    @Test func geoJSONSource_getData_shouldDispatchCommand() async throws {
        let executor = MockExecutor(result: .string("{\"type\":\"FeatureCollection\"}"))
        let mapView = MTMapView(frame: .zero)
        mapView.bridge?.executor = executor

        let source = MTGeoJSONSource(identifier: "data-source", jsonString: "{}")
        
        let data = try await source.getData(in: mapView)
        #expect(data == "{\"type\":\"FeatureCollection\"}")
        
        let command = executor.lastCommand as? GetDataFromSource
        #expect(command?.sourceId == "data-source")
        #expect(command?.toJS() == "JSON.stringify(await \(MTBridge.mapObject).getSource(\"data-source\").getData());")
    }

    @MainActor
    @Test func geoJSONSource_updateData_shouldDispatchCommand() async throws {
        let executor = MockExecutor(result: .null)
        let mapView = MTMapView(frame: .zero)
        mapView.bridge?.executor = executor

        let source = MTGeoJSONSource(identifier: "data-source", jsonString: "{}")
        
        var diff = MTGeoJSONSourceDiff()
        diff.add = ["{\"type\":\"Feature\"}"]
        diff.remove = ["feature1", 123]
        
        await source.updateData(diff: diff, in: mapView)
        
        let command = executor.lastCommand as? UpdateDataInSource
        #expect(command?.sourceId == "data-source")
        
        let addArrayStr = "[{\"type\":\"Feature\"}]"
        let addBase64 = Data(addArrayStr.utf8).base64EncodedString()
        let removeJSON = "[\"feature1\",123]"
        
        let js = command?.toJS()
        #expect(js?.contains("\(MTBridge.mapObject).getSource(\"data-source\").updateData({") == true)
        #expect(js?.contains("add: JSON.parse(atob('\(addBase64)'))") == true)
        #expect(js?.contains("remove: \(removeJSON)") == true)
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
