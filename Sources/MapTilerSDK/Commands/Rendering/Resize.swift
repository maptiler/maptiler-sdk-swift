//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  Resize.swift
//  MapTilerSDK
//

package struct Resize: MTCommand {
    package func toJS() -> JSString {
        return "\(MTBridge.mapObject).resize();"
    }
}
