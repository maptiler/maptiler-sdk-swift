//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Testing
@testable import MapTilerSDK

@Suite
struct URLSecretsTests {
    let apiKey = "abcDEF123456"

    @Test func urlKeyAndSessionId_areRedacted() {
        let text = "Failed: https://api.maptiler.com/tiles/v3/0/0/0.pbf?key=abc123&mtsid=xyz&lang=en"
        #expect(
            text.redactingURLSecrets() ==
            "Failed: https://api.maptiler.com/tiles/v3/0/0/0.pbf?key=REDACTED&mtsid=REDACTED&lang=en"
        )
    }

    @Test func bareAPIKey_isRedacted() {
        let text = #"Exception occurred for: SetAPIKey(apiKey: "\#(apiKey)"): boom"#
        #expect(
            text.redactingSecrets(apiKey: apiKey) ==
            #"Exception occurred for: SetAPIKey(apiKey: "REDACTED"): boom"#
        )
    }

    @Test func urlAndBareAPIKey_areBothRedacted() {
        let text = "key \(apiKey) at https://api.maptiler.com/maps/streets/style.json?key=\(apiKey)"
        #expect(
            text.redactingSecrets(apiKey: apiKey) ==
            "key REDACTED at https://api.maptiler.com/maps/streets/style.json?key=REDACTED"
        )
    }

    @Test func missingOrShortAPIKey_onlyRedactsURLSecrets() {
        let text = "test value ?key=test"
        #expect(text.redactingSecrets(apiKey: nil) == "test value ?key=REDACTED")
        #expect(text.redactingSecrets(apiKey: "test") == "test value ?key=REDACTED")
    }

    @Test func commandLogsUseTypeName_notFields() {
        let command: MTCommand = SetAPIKey(apiKey: apiKey)
        #expect("\(type(of: command))" == "SetAPIKey")
    }
}
