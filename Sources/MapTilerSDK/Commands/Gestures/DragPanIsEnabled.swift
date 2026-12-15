//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  DragPanIsEnabled.swift
//  MapTilerSDK
//

package struct DragPanIsEnabled: MTValueCommand {
    package func toJS() -> JSString {
        return "\(MTBridge.mapObject).dragPan.isEnabled();"
    }
}
