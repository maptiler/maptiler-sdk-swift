//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  GetRTLTextPluginStatus.swift
//  MapTilerSDK
//

package struct GetRTLTextPluginStatus: MTValueCommand {
    package func toJS() -> JSString {
        return "maptilersdk.getRTLTextPluginStatus();"
    }
}
