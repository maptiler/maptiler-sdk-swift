//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  GetMaxParallelImageRequests.swift
//  MapTilerSDK
//

package struct GetMaxParallelImageRequests: MTValueCommand {
    package func toJS() -> JSString {
        return "maptilersdk.getMaxParallelImageRequests();"
    }
}
