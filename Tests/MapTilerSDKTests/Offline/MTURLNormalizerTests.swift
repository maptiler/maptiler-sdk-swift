//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Testing
import Foundation
@testable import MapTilerSDK

// Serialized because the EU endpoint tests toggle the global MTConfig API host.
@Suite(.serialized)
struct MTURLNormalizerTests {
    
    @Test func testNormalURLWithoutKey() {
        let url = URL(string: "https://api.maptiler.com/maps/streets-v4/style.json")!
        let normalized = MTURLNormalizer.normalize(url: url, apiKey: "MY_KEY")
        #expect(normalized.absoluteString == "https://api.maptiler.com/maps/streets-v4/style.json?key=MY_KEY")
    }

    @Test func testNormalURLWithKey() {
        let url = URL(string: "https://api.maptiler.com/maps/streets-v4/style.json?key=EXISTING_KEY")!
        let normalized = MTURLNormalizer.normalize(url: url, apiKey: "MY_KEY")
        #expect(normalized.absoluteString == "https://api.maptiler.com/maps/streets-v4/style.json?key=EXISTING_KEY")
    }

    @Test func testMaptilerSchemeWithoutKey() {
        let url = URL(string: "maptiler://maps/streets-v4/style.json")!
        let normalized = MTURLNormalizer.normalize(url: url, apiKey: "MY_KEY")
        #expect(normalized.absoluteString == "https://api.maptiler.com/maps/streets-v4/style.json?key=MY_KEY")
    }

    @Test func testMaptilerSchemeWithKey() {
        let url = URL(string: "maptiler://maps/streets-v4/style.json?key=EXISTING_KEY")!
        let normalized = MTURLNormalizer.normalize(url: url, apiKey: "MY_KEY")
        #expect(normalized.absoluteString == "https://api.maptiler.com/maps/streets-v4/style.json?key=EXISTING_KEY")
    }

    @Test func testURLWithOtherQueryParametersWithoutKey() {
        let url = URL(string: "https://api.maptiler.com/tiles/v3/tiles.json?foo=bar")!
        let normalized = MTURLNormalizer.normalize(url: url, apiKey: "MY_KEY")
        
        let components = URLComponents(url: normalized, resolvingAgainstBaseURL: false)
        #expect(components?.queryItems?.contains(where: { $0.name == "key" && $0.value == "MY_KEY" }) == true)
        #expect(components?.queryItems?.contains(where: { $0.name == "foo" && $0.value == "bar" }) == true)
    }
    
    @Test func testURLWithOtherQueryParametersWithKey() {
        let url = URL(string: "https://api.maptiler.com/tiles/v3/tiles.json?foo=bar&key=OLD_KEY")!
        let normalized = MTURLNormalizer.normalize(url: url, apiKey: "MY_KEY")
        
        let components = URLComponents(url: normalized, resolvingAgainstBaseURL: false)
        #expect(components?.queryItems?.contains(where: { $0.name == "key" && $0.value == "OLD_KEY" }) == true)
        #expect(components?.queryItems?.contains(where: { $0.name == "key" && $0.value == "MY_KEY" }) == false)
        #expect(components?.queryItems?.contains(where: { $0.name == "foo" && $0.value == "bar" }) == true)
    }
    
    @Test func testMalformedURLFallback() {
        // Just checking that an empty path works too
        let url = URL(string: "maptiler://")!
        let normalized = MTURLNormalizer.normalize(url: url, apiKey: "MY_KEY")
        #expect(normalized.absoluteString == "https://api.maptiler.com/?key=MY_KEY")
    }

    @Test func testAsyncNormalizeWithConfig() async {
        let key = "CONFIG_KEY"
        await MTConfig.shared.setAPIKey(key)
        
        let url = URL(string: "maptiler://maps/streets-v4/style.json")!
        let normalized = await MTURLNormalizer.normalize(url: url)
        
        #expect(normalized.absoluteString == "https://api.maptiler.com/maps/streets-v4/style.json?key=\(key)")
    }

    @Test func testDefaultApiEndpoints() async {
        await MTConfig.shared.setUseEuEndpoints(false)

        #expect(MTConfig.shared.useEuEndpoints == false)
        #expect(MTConfig.shared.apiHost == "api.maptiler.com")
        #expect(MTConfig.shared.apiURL == "https://api.maptiler.com/")
    }

    @Test func testEuApiEndpoints() async {
        await MTConfig.shared.setUseEuEndpoints(true)

        #expect(MTConfig.shared.useEuEndpoints == true)
        #expect(MTConfig.shared.apiHost == "api.maptiler.eu")
        #expect(MTConfig.shared.apiURL == "https://api.maptiler.eu/")

        let url = URL(string: "maptiler://maps/streets-v4/style.json")!
        let normalized = MTURLNormalizer.normalize(url: url, apiKey: "KEY")
        #expect(normalized.absoluteString == "https://api.maptiler.eu/maps/streets-v4/style.json?key=KEY")

        let styleURL = MTMapReferenceStyle.streets.fetchStyleURL(apiKey: "KEY")
        #expect(styleURL?.absoluteString == "https://api.maptiler.eu/maps/streets-v4/style.json?key=KEY")

        let offlineStyleURL = MTOfflineEndpoints.style(mapId: "streets-v4", apiKey: "KEY")
        #expect(offlineStyleURL?.absoluteString == "https://api.maptiler.eu/maps/streets-v4/style.json?key=KEY")

        await MTConfig.shared.setUseEuEndpoints(false)
        #expect(MTConfig.shared.apiHost == "api.maptiler.com")
        #expect(MTConfig.shared.apiURL == "https://api.maptiler.com/")
    }

    @Test func testOtherHostsGetNoCredentials() {
        let url = URL(string: "https://tiles.example.com/style.json?foo=bar")!
        let normalized = MTURLNormalizer.normalize(url: url, apiKey: "MY_KEY", sessionId: "SESSION")
        #expect(normalized == url)
    }

    @Test func testMapTilerHostsGetCredentials() {
        for host in ["api.maptiler.com", "api.maptiler.eu", "cdn.maptiler.com"] {
            let url = URL(string: "https://\(host)/tiles/v3/tiles.json")!
            let normalized = MTURLNormalizer.normalize(url: url, apiKey: "MY_KEY", sessionId: "SESSION")
            #expect(normalized.absoluteString == "https://\(host)/tiles/v3/tiles.json?key=MY_KEY&mtsid=SESSION")
        }
        let lookalike = URL(string: "https://maptiler.com.example.com/tiles.json")!
        #expect(MTURLNormalizer.normalize(url: lookalike, apiKey: "MY_KEY") == lookalike)
    }

    @Test func testRemovingCredentials() {
        #expect(
            MTURLNormalizer.removingCredentials(
                from: "https://api.maptiler.com/tiles/v3/{z}/{x}/{y}?key=K&mtsid=S&foo=bar",
                apiKey: "K"
            ) == "https://api.maptiler.com/tiles/v3/{z}/{x}/{y}?foo=bar"
        )
        #expect(
            MTURLNormalizer.removingCredentials(from: "https://api.maptiler.eu/fonts/{fontstack}/{range}.pbf?key=K", apiKey: "K")
                == "https://api.maptiler.eu/fonts/{fontstack}/{range}.pbf"
        )
        // Other providers keep their own credentials, since they are not added back on download.
        let other = "https://tiles.example.com/{z}/{x}/{y}.png?key=THEIR_KEY"
        #expect(MTURLNormalizer.removingCredentials(from: other, apiKey: "THEIR_KEY") == other)
    }

    @Test func testRemovingCredentialsKeepsOtherKeys() {
        // A key other than the MTConfig one (e.g. from a custom style URL) is kept, so downloads use it.
        #expect(
            MTURLNormalizer.removingCredentials(
                from: "https://api.maptiler.com/maps/custom/style.json?key=STYLE_KEY&mtsid=S",
                apiKey: "CONFIG_KEY"
            ) == "https://api.maptiler.com/maps/custom/style.json?key=STYLE_KEY"
        )
        #expect(
            MTURLNormalizer.removingCredentials(from: "https://api.maptiler.com/tiles/v3/{z}/{x}/{y}?key=K", apiKey: nil)
                == "https://api.maptiler.com/tiles/v3/{z}/{x}/{y}?key=K"
        )
        // The kept key is used on download instead of the MTConfig key.
        let normalized = MTURLNormalizer.normalize(
            url: URL(string: "https://api.maptiler.com/maps/custom/style.json?key=STYLE_KEY")!,
            apiKey: "CONFIG_KEY"
        )
        #expect(normalized.absoluteString == "https://api.maptiler.com/maps/custom/style.json?key=STYLE_KEY")
    }
}

