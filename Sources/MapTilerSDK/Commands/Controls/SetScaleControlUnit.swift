//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  SetScaleControlUnit.swift
//  MapTilerSDK
//

import Foundation

package struct SetScaleControlUnit: MTCommand {
    var unit: MTUnit

    package func toJS() -> JSString {
        return """
        var controls = \(MTBridge.mapObject)._controls;
        if (controls) {
            for (var i = 0; i < controls.length; i++) {
                if (controls[i] instanceof \(MTBridge.sdkObject).ScaleControl) {
                    controls[i].setUnit('\(unit.rawValue)');
                }
            }
        }
        """
    }
}
