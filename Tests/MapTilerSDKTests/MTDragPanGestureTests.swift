//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTDragPanGestureTests.swift
//  MapTilerSDK
//

import Testing
@testable import MapTilerSDK

struct MTDragPanGestureTests {
    @Test func testDragPanIsEnabledCommand() {
        let command = DragPanIsEnabled()
        let expectedJS = "\(MTBridge.mapObject).dragPan.isEnabled();"
        #expect(command.toJS() == expectedJS)
    }

    @Test func testDragPanIsActiveCommand() {
        let command = DragPanIsActive()
        let expectedJS = "\(MTBridge.mapObject).dragPan.isActive();"
        #expect(command.toJS() == expectedJS)
    }
}
