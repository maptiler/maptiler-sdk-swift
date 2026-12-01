//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTRemoveMapTests.swift
//  MapTilerSDKTests
//

import Testing
@testable import MapTilerSDK

@Suite("Remove Map Command Tests")
struct MTRemoveMapTests {

    @Test("toJS generates the correct javascript command")
    func testToJS() async throws {
        let command = RemoveMap()
        #expect(command.toJS() == "map.remove();")
    }

}
