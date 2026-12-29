//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Foundation

// Normalizes MapTiler URLs for offline usage.
internal struct MTURLNormalizer {

    // Normalizes a URL by ensuring it uses the HTTPS scheme, points to the correct MapTiler API host,
    // and includes the API key from `MTConfig.shared` if it isn't already present.
    internal static func normalize(url: URL) async -> URL {
        let apiKey = await MTConfig.shared.getAPIKey() ?? ""
        let sessionId = await MTConfig.shared.getMaptilerSessionId()
        return normalize(url: url, apiKey: apiKey, sessionId: sessionId)
    }

    // Normalizes a URL by ensuring it uses the HTTPS scheme, points to the correct MapTiler API host,
    // and includes the provided API key as a query parameter if it isn't already present.
    // URLs of other hosts are returned unchanged, so the API key and session id are never sent to them.
    internal static func normalize(url: URL, apiKey: String, sessionId: String? = nil) -> URL {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return url
        }

        // Handle custom maptiler:// scheme
        if components.scheme == "maptiler" {
            let originalHost = components.host ?? ""
            let originalPath = components.path

            components.scheme = "https"
            components.host = MTConfig.shared.apiHost

            // Map maptiler://<host>/<path> to https://<MTConfig.apiHost>/<host>/<path>
            var newPath = "/" + originalHost
            if !originalPath.isEmpty {
                if !originalPath.hasPrefix("/") {
                    newPath += "/"
                }
                newPath += originalPath
            }
            components.path = newPath
        }

        guard let host = components.host, isMapTilerHost(host) else {
            return url
        }

        // Ensure query parameter "key" is present
        var queryItems = components.queryItems ?? []
        if !queryItems.contains(where: { $0.name == "key" }) {
            queryItems.append(URLQueryItem(name: "key", value: apiKey))
        }

        // Ensure query parameter "mtsid" is present if sessionId is provided
        if let sessionId = sessionId, !sessionId.isEmpty, !queryItems.contains(where: { $0.name == "mtsid" }) {
            queryItems.append(URLQueryItem(name: "mtsid", value: sessionId))
        }

        components.queryItems = queryItems

        return components.url ?? url
    }

    // Removes the API key and session id from a MapTiler URL or URL template, so it can be stored on disk.
    // They are added back by `normalize(url:)` when the URL is requested.
    // Only the `MTConfig` key (`apiKey`) is removed: a different key, e.g. one in a custom style URL, would be
    // replaced by the `MTConfig` key on download, which may not have access to the resource.
    internal static func removingCredentials(from urlString: String, apiKey: String?) -> String {
        guard urlString.hasPrefix("maptiler://") || host(of: urlString).map(isMapTilerHost) == true else {
            return urlString
        }

        let parts = urlString.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
        guard parts.count == 2 else {
            return urlString
        }

        let query = parts[1].split(separator: "&").filter { item in
            if item.hasPrefix("mtsid=") {
                return false
            }
            if item.hasPrefix("key="), let apiKey {
                let value = String(item.dropFirst("key=".count))
                return (value.removingPercentEncoding ?? value) != apiKey
            }
            return true
        }
        return query.isEmpty ? String(parts[0]) : "\(parts[0])?\(query.joined(separator: "&"))"
    }

    internal static func isMapTilerHost(_ host: String) -> Bool {
        let host = host.lowercased()
        let domains = ["maptiler.com", "maptiler.eu"]
        return host == MTConfig.shared.apiHost
            || domains.contains { host == $0 || host.hasSuffix(".\($0)") }
    }

    // The host of a URL string, also for URL templates that `URL` cannot parse (e.g. containing `{z}`).
    private static func host(of urlString: String) -> String? {
        guard let schemeEnd = urlString.range(of: "://") else {
            return nil
        }
        let authority = urlString[schemeEnd.upperBound...].prefix { $0 != "/" && $0 != "?" && $0 != "#" }
        let hostAndPort = authority.split(separator: "@").last ?? authority[...]
        return hostAndPort.split(separator: ":").first.map(String.init)
    }
}
