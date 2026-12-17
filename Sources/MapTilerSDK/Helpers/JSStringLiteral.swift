//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//
//  JSStringLiteral.swift
//  MapTilerSDK
//

import Foundation

package extension String {
    /// Returns the string as a double-quoted string literal, safe to embed in a bridge command.
    func toJSStringLiteral() -> JSString {
        var result = "\""
        result.reserveCapacity(utf8.count + 2)

        for scalar in unicodeScalars {
            switch scalar {
            case "\"":
                result += "\\\""
            case "\\":
                result += "\\\\"
            case "\n":
                result += "\\n"
            case "\r":
                result += "\\r"
            case "\t":
                result += "\\t"
            case "\u{08}":
                result += "\\b"
            case "\u{0C}":
                result += "\\f"
            case "\u{2028}":
                result += "\\u2028"
            case "\u{2029}":
                result += "\\u2029"
            default:
                if scalar.value < 0x20 || scalar.value == 0x7F {
                    result += String(format: "\\u%04x", scalar.value)
                } else {
                    result.unicodeScalars.append(scalar)
                }
            }
        }

        result += "\""
        return result
    }
}

package extension Array where Element == String {
    /// Returns the strings as an array literal, each element encoded with `toJSStringLiteral()`.
    func toJSArrayLiteral() -> JSString {
        return "[" + map { $0.toJSStringLiteral() }.joined(separator: ",") + "]"
    }
}
