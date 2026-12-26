//
// Copyright (c) 2026, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Foundation

private let secretQueryParamRegex = try? NSRegularExpression(
    pattern: #"([?&](?:key|mtsid)=)[^&#\s"')]*"#,
    options: [.caseInsensitive]
)

private let minRedactableAPIKeyLength = 8

extension String {
    /// Replaces API key and session id query values in any URLs inside the text, so it is safe to log.
    package func redactingURLSecrets() -> String {
        guard let regex = secretQueryParamRegex else { return self }
        let range = NSRange(startIndex..., in: self)
        return regex.stringByReplacingMatches(in: self, range: range, withTemplate: "$1REDACTED")
    }

    /// Redacts URL secrets and any occurrence of the API key itself, so it is safe to log.
    package func redactingSecrets(apiKey: String?) -> String {
        let redacted = redactingURLSecrets()

        // Very short values are placeholders, and replacing them would mangle unrelated text.
        guard let apiKey, apiKey.count >= minRedactableAPIKeyLength else { return redacted }

        return redacted.replacingOccurrences(of: apiKey, with: "REDACTED")
    }
}
