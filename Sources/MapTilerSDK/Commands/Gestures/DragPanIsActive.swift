//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  DragPanIsActive.swift
//  MapTilerSDK
//

package struct DragPanIsActive: MTValueCommand {
    package func toJS() -> JSString {
        return "\(MTBridge.mapObject).dragPan.isActive();"
    }
}
