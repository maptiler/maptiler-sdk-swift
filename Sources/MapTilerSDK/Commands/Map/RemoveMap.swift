//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  RemoveMap.swift
//  MapTilerSDK
//

package struct RemoveMap: MTCommand {
    package func toJS() -> JSString {
        return "\(MTBridge.mapObject).remove();"
    }
}
