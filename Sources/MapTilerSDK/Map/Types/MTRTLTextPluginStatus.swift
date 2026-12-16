//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTRTLTextPluginStatus.swift
//  MapTilerSDK
//

/// Represents the status of the RTL text plugin.
public enum MTRTLTextPluginStatus: String, Sendable {
    case unavailable
    case deferred
    case loading
    case loaded
    case error
}
