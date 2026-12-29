//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  EnableGlobeProjection.swift
//  MapTilerSDK
//

package struct EnableGlobeProjection: MTCommand {
    package func toJS() -> JSString {
        // Persisted, so the JS SDK keeps the projection when the style changes.
        return "\(MTBridge.mapObject).setProjection('globe', { persist: true });"
    }
}
