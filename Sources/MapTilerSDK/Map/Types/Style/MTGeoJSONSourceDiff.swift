//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTGeoJSONSourceDiff.swift
//  MapTilerSDK
//

import Foundation

/// Defines a set of changes to apply to an existing GeoJSON source.
public struct MTGeoJSONSourceDiff: Sendable, Codable {
    /// Array of GeoJSON Feature strings to add.
    public var add: [String]?

    /// Array of GeoJSON Feature strings to update.
    public var update: [String]?

    /// Array of Feature IDs to remove.
    public var remove: [MTFeatureIdentifier.ID]?

    public init(add: [String]? = nil, update: [String]? = nil, remove: [MTFeatureIdentifier.ID]? = nil) {
        self.add = add
        self.update = update
        self.remove = remove
    }
}
