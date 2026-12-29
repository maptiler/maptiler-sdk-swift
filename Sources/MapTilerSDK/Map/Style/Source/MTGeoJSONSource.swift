//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  MTGeoJSONSource.swift
//  MapTilerSDK
//

import Foundation

/// A geojson source.
public class MTGeoJSONSource: MTSource, @unchecked Sendable, Codable {
    /// Unique id of the source.
    public var identifier: String

    /// URL pointing to the geojson resource.
    public var url: URL?

    /// GeoJSON String.
    ///
    /// GeoJSON string parses coordinates as Longitude, Latitude pairs, in that order.
    public var jsonString: String?

    /// Type of the source.
    public private(set) var type: MTSourceType = .geojson

    /// Attribution to be displayed when the map is shown to a user.
    public var attribution: String?

    /// Size of the tile buffer on each side.
    ///
    /// Optional number between 0 and 512 inclusive. A value of 0 produces no buffer.
    /// A value of 512 produces a buffer as wide as the tile itself.
    /// Larger values produce fewer rendering artifacts near tile edges and slower performance.
    /// - Note: Defaults to 128.
    public var buffer: Int? = 128

    /// If the data is a collection of point features, sets the points by radius into groups.
    ///
    /// - Note: Defaults to false.
    public var isCluster: Bool = false

    /// Max zoom on which to cluster points if clustering is enabled.
    ///
    /// Defaults to one zoom less than maxzoom (so that last zoom features are not clustered).
    public var clusterMaxZoom: Double?

    /// Radius of each cluster if clustering is enabled.
    ///
    /// A value of 512 indicates a radius equal to the width of a tile.
    /// - Note: Defaults to 50.
    public var clusterRadius: Double? = 50

    /// Maximum zoom level at which to create vector tiles.
    ///
    /// Higher value means greater detail at high zoom levels.
    /// - Note: Defaults to 18.
    public var maxZoom: Double? = 18

    /// Douglas-Peucker simplification tolerance.
    ///
    /// Higher value means simpler geometries and faster performance.
    /// - Note: Defaults to 0.375
    public var tolerance: Double? = 0.375

    /// Specifices whether to calculate line distance metrics
    public var lineMetrics: Bool? = false

    /// Initializes the source with unique id and url to TileJSON resource.
    public init(identifier: String, url: URL) {
        self.identifier = identifier
        self.url = url
    }

    /// Initializes the source with unique id and GeoJSON string.
    ///
    /// GeoJSON string parses coordinates as Longitude, Latitude pairs, in that order.
    public init(identifier: String, jsonString: String) {
        self.identifier = identifier
        self.jsonString = jsonString
    }

    /// Initializes the source with all the options.
    public init(
        identifier: String,
        url: URL? = nil,
        attribution: String? = nil,
        buffer: Int? = 128,
        isCluster: Bool = false,
        clusterMaxZoom: Double? = nil,
        clusterRadius: Double? = 50,
        maxZoom: Double? = 18,
        tolerance: Double? = 0.375,
        lineMetrics: Bool? = false
    ) {
        self.identifier = identifier
        self.url = url
        self.attribution = attribution
        self.buffer = buffer
        self.isCluster = isCluster
        self.clusterMaxZoom = clusterMaxZoom
        self.clusterRadius = clusterRadius
        self.maxZoom = maxZoom
        self.tolerance = tolerance
        self.lineMetrics = lineMetrics
    }

    /// Initializes the source from the decoder.
    public required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        identifier = try container.decode(String.self, forKey: .identifier)
        url = try URL(string: container.decode(String.self, forKey: .url))
        type = try container.decode(MTSourceType.self, forKey: .type)
        attribution = try container.decode(String.self, forKey: .attribution)
        buffer = try container.decode(Int.self, forKey: .buffer)
        isCluster = try container.decode(Bool.self, forKey: .isCluster)
        clusterMaxZoom = try container.decode(Double.self, forKey: .clusterMaxZoom)
        clusterRadius = try container.decode(Double.self, forKey: .clusterRadius)
        maxZoom = try container.decode(Double.self, forKey: .maxZoom)
        tolerance = try container.decode(Double.self, forKey: .tolerance)
        lineMetrics = try container.decode(Bool.self, forKey: .lineMetrics)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        if let url = url {
            if url.isFileURL {
                try container.encode("JSON.parse(atob('\(Data(contentsOf: url).base64EncodedString())'))", forKey: .url)
            } else {
                try container.encode(url, forKey: .url)
            }
        } else if let jsonString = jsonString {
            try container.encode("JSON.parse(atob('\(Data(jsonString.utf8).base64EncodedString())'))", forKey: .url)
        }

        try container.encode(type, forKey: .type)
        try container.encodeIfPresent(attribution, forKey: .attribution)
        try container.encode(buffer, forKey: .buffer)
        try container.encode(isCluster, forKey: .isCluster)
        try container.encodeIfPresent(clusterMaxZoom, forKey: .clusterMaxZoom)
        try container.encodeIfPresent(clusterRadius, forKey: .clusterRadius)
        try container.encodeIfPresent(maxZoom, forKey: .maxZoom)
        try container.encodeIfPresent(tolerance, forKey: .tolerance)
        try container.encodeIfPresent(lineMetrics, forKey: .lineMetrics)
    }

    package enum CodingKeys: String, CodingKey {
        case identifier = "id"
        case url = "data"
        case type
        case attribution
        case buffer
        case isCluster = "cluster"
        case clusterMaxZoom
        case clusterRadius
        case maxZoom = "maxzoom"
        case tolerance
        case lineMetrics
    }

    /// Sets the data of the source.
    ///
    /// Used for updating the source data.
    /// - Parameters:
    ///    - data: url to GeoJSON resource.
    ///    - mapView: MTMapView which holds the source.
    ///    - completionHandler: A handler block to execute when function finishes.
    @MainActor
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setData(data: URL, in mapView: MTMapView, completionHandler: ((Result<Void, MTError>) -> Void)? = nil) {
        mapView.setData(data: data, to: self, completionHandler: completionHandler)
    }

    /// Sets the GeoJSON data of the source.
    ///
    /// Used for updating the source data.
    /// - Parameters:
    ///    - geoJSON: GeoJSON string.
    ///    - mapView: MTMapView which holds the source.
    ///    - completionHandler: A handler block to execute when function finishes.
    @MainActor
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setData(
        geoJSON: String,
        in mapView: MTMapView,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        let command = SetGeoJSONDataToSource(sourceId: self.identifier, geoJSON: geoJSON)
        mapView.runCommand(command, completion: completionHandler)
    }

    /// Gets the current data of the source.
    /// - Parameters:
    ///    - mapView: MTMapView which holds the source.
    ///    - completionHandler: A handler block to execute when function finishes.
    @MainActor
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getData(in mapView: MTMapView, completionHandler: @escaping (Result<String, MTError>) -> Void) {
        let command = GetDataFromSource(sourceId: self.identifier)
        mapView.runCommandWithStringReturnValue(command, completion: completionHandler)
    }

    /// Updates the data of the source.
    /// - Parameters:
    ///    - diff: The diff object containing add, update, and remove arrays.
    ///    - mapView: MTMapView which holds the source.
    ///    - completionHandler: A handler block to execute when function finishes.
    @MainActor
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func updateData(
        diff: MTGeoJSONSourceDiff,
        in mapView: MTMapView,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        let command = UpdateDataInSource(sourceId: self.identifier, diff: diff)
        mapView.runCommand(command, completion: completionHandler)
    }

    /// Retrieves the serialized source definition from the map.
    /// - Parameters:
    ///   - mapView: MTMapView which holds the source.
    ///   - completionHandler: A handler block to execute when function finishes.
    @MainActor
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getSource(in mapView: MTMapView, completionHandler: @escaping (Result<String?, MTError>) -> Void) {
        mapView.getSource(id: self.identifier, completionHandler: completionHandler)
    }

    /// Fetches the zoom at which the given cluster expands.
    /// - Parameters:
    ///   - clusterId: The cluster id.
    ///   - mapView: MTMapView which holds the source.
    ///   - completionHandler: A handler block to execute when function finishes.
    @MainActor
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getClusterExpansionZoom(
        clusterId: Int,
        in mapView: MTMapView,
        completionHandler: @escaping (Result<Int, MTError>) -> Void
    ) {
        let command = GetClusterExpansionZoom(sourceId: self.identifier, clusterId: clusterId)
        mapView.runCommandWithDoubleReturnValue(command) { result in
            switch result {
            case .success(let zoom):
                completionHandler(.success(Int(zoom)))
            case .failure(let error):
                completionHandler(.failure(error))
            }
        }
    }

    /// Fetches the children of the given cluster on the next zoom level.
    /// - Parameters:
    ///   - clusterId: The cluster id.
    ///   - mapView: MTMapView which holds the source.
    ///   - completionHandler: A handler block to execute when function finishes.
    @MainActor
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getClusterChildren(
        clusterId: Int,
        in mapView: MTMapView,
        completionHandler: @escaping (Result<String, MTError>) -> Void
    ) {
        let command = GetClusterChildren(sourceId: self.identifier, clusterId: clusterId)
        mapView.runCommandWithStringReturnValue(command, completion: completionHandler)
    }

    /// Fetches the original points that belong to the cluster.
    /// - Parameters:
    ///   - clusterId: The cluster id.
    ///   - limit: The number of features to return.
    ///   - offset: The offset.
    ///   - mapView: MTMapView which holds the source.
    ///   - completionHandler: A handler block to execute when function finishes.
    @MainActor
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func getClusterLeaves(
        clusterId: Int,
        limit: Int,
        offset: Int,
        in mapView: MTMapView,
        completionHandler: @escaping (Result<String, MTError>) -> Void
    ) {
        let command = GetClusterLeaves(sourceId: self.identifier, clusterId: clusterId, limit: limit, offset: offset)
        mapView.runCommandWithStringReturnValue(command, completion: completionHandler)
    }

    /// Sets the cluster options.
    /// - Parameters:
    ///   - isCluster: Whether clustering is enabled.
    ///   - clusterMaxZoom: Max zoom on which to cluster points.
    ///   - clusterRadius: Radius of each cluster.
    ///   - mapView: MTMapView which holds the source.
    ///   - completionHandler: A handler block to execute when function finishes.
    @MainActor
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func setClusterOptions(
        isCluster: Bool? = nil,
        clusterMaxZoom: Double? = nil,
        clusterRadius: Double? = nil,
        in mapView: MTMapView,
        completionHandler: ((Result<Void, MTError>) -> Void)? = nil
    ) {
        let command = SetClusterOptions(
            sourceId: self.identifier,
            isCluster: isCluster,
            clusterMaxZoom: clusterMaxZoom,
            clusterRadius: clusterRadius
        )
        mapView.runCommand(command, completion: completionHandler)
    }
}

// Concurrency
extension MTGeoJSONSource {
    /// Sets the data of the source.
    ///
    /// Used for updating the source data.
    /// - Parameters:
    ///    - data: url to GeoJSON resource.
    ///    - mapView: MTMapView which holds the source.
    @MainActor
    public func setData(data: URL, in mapView: MTMapView) async {
        await withCheckedContinuation { continuation in
            setData(data: data, in: mapView) { _ in
                continuation.resume()
            }
        }
    }

    /// Sets the GeoJSON data of the source.
    ///
    /// Used for updating the source data.
    /// - Parameters:
    ///    - geoJSON: GeoJSON string.
    ///    - mapView: MTMapView which holds the source.
    @MainActor
    public func setData(geoJSON: String, in mapView: MTMapView) async {
        await withCheckedContinuation { continuation in
            setData(geoJSON: geoJSON, in: mapView) { _ in
                continuation.resume()
            }
        }
    }

    /// Gets the current data of the source.
    /// - Parameters:
    ///    - mapView: MTMapView which holds the source.
    @MainActor
    public func getData(in mapView: MTMapView) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            getData(in: mapView) { result in
                continuation.resume(with: result)
            }
        }
    }

    /// Updates the data of the source.
    /// - Parameters:
    ///    - diff: The diff object containing add, update, and remove arrays.
    ///    - mapView: MTMapView which holds the source.
    @MainActor
    public func updateData(diff: MTGeoJSONSourceDiff, in mapView: MTMapView) async {
        await withCheckedContinuation { continuation in
            updateData(diff: diff, in: mapView) { _ in
                continuation.resume()
            }
        }
    }

    /// Retrieves the serialized source definition from the map.
    /// - Parameters:
    ///   - mapView: MTMapView which holds the source.
    @MainActor
    public func getSource(in mapView: MTMapView) async -> String? {
        await mapView.getSource(id: self.identifier)
    }

    /// Fetches the zoom at which the given cluster expands.
    /// - Parameters:
    ///   - clusterId: The cluster id.
    ///   - mapView: MTMapView which holds the source.
    @MainActor
    public func getClusterExpansionZoom(clusterId: Int, in mapView: MTMapView) async throws -> Int {
        try await withCheckedThrowingContinuation { continuation in
            getClusterExpansionZoom(clusterId: clusterId, in: mapView) { result in
                continuation.resume(with: result)
            }
        }
    }

    /// Fetches the children of the given cluster on the next zoom level.
    /// - Parameters:
    ///   - clusterId: The cluster id.
    ///   - mapView: MTMapView which holds the source.
    @MainActor
    public func getClusterChildren(clusterId: Int, in mapView: MTMapView) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            getClusterChildren(clusterId: clusterId, in: mapView) { result in
                continuation.resume(with: result)
            }
        }
    }

    /// Fetches the original points that belong to the cluster.
    /// - Parameters:
    ///   - clusterId: The cluster id.
    ///   - limit: The number of features to return.
    ///   - offset: The offset.
    ///   - mapView: MTMapView which holds the source.
    @MainActor
    public func getClusterLeaves(
        clusterId: Int,
        limit: Int,
        offset: Int,
        in mapView: MTMapView
    ) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            getClusterLeaves(clusterId: clusterId, limit: limit, offset: offset, in: mapView) { result in
                continuation.resume(with: result)
            }
        }
    }

    /// Sets the cluster options.
    /// - Parameters:
    ///   - isCluster: Whether clustering is enabled.
    ///   - clusterMaxZoom: Max zoom on which to cluster points.
    ///   - clusterRadius: Radius of each cluster.
    ///   - mapView: MTMapView which holds the source.
    @MainActor
    public func setClusterOptions(
        isCluster: Bool? = nil,
        clusterMaxZoom: Double? = nil,
        clusterRadius: Double? = nil,
        in mapView: MTMapView
    ) async {
        await withCheckedContinuation { continuation in
            setClusterOptions(
                isCluster: isCluster,
                clusterMaxZoom: clusterMaxZoom,
                clusterRadius: clusterRadius,
                in: mapView
            ) { _ in
                continuation.resume()
            }
        }
    }
}

// DSL
extension MTGeoJSONSource {
    /// Adds source to map DSL style.
    ///
    /// Prefer ``MTStyle/addSource(_:)`` on MTMapView instead.
    public func addToMap(_ mapView: MTMapView) {
        Task {
            let source = MTGeoJSONSource(
                identifier: self.identifier,
                url: self.url,
                attribution: self.attribution,
                buffer: self.buffer,
                isCluster: self.isCluster,
                clusterMaxZoom: self.clusterMaxZoom,
                clusterRadius: self.clusterRadius,
                maxZoom: self.maxZoom,
                tolerance: self.tolerance,
                lineMetrics: self.lineMetrics
            )

            do {
                try await mapView.style?.addSource(source)
            } catch {
                MTLogger.log("Failed to add source \(source.identifier): \(error)", type: .error)
            }
        }
    }
}
