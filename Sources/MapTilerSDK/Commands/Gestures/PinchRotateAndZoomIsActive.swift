//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  PinchRotateAndZoomIsActive.swift
//  MapTilerSDK
//

package struct PinchRotateAndZoomIsActive: MTValueCommand {
    package func toJS() -> JSString {
        return "\(MTBridge.mapObject).touchZoomRotate.isActive();"
    }
}
