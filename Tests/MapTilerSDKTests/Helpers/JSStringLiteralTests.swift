//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Testing
@testable import MapTilerSDK

import CoreLocation

@Suite
struct JSStringLiteralTests {
    // Contains a single quote, a double quote, a backslash and a newline.
    let tricky = "a'b\"c\\d\ne"
    let trickyLiteral = #""a'b\"c\\d\ne""#

    @Test func plainString_isWrappedInDoubleQuotes() {
        #expect("water".toJSStringLiteral() == #""water""#)
    }

    @Test func emptyString_isEmptyLiteral() {
        #expect("".toJSStringLiteral() == #""""#)
    }

    @Test func singleQuote_isNotEscaped() {
        #expect("O'Brien".toJSStringLiteral() == #""O'Brien""#)
    }

    @Test func doubleQuote_isEscaped() {
        #expect("say \"hi\"".toJSStringLiteral() == #""say \"hi\"""#)
    }

    @Test func backslash_isEscaped() {
        #expect("C:\\path".toJSStringLiteral() == #""C:\\path""#)
    }

    @Test func newlineCarriageReturnAndTab_useShortEscapes() {
        #expect("a\nb\rc\td".toJSStringLiteral() == #""a\nb\rc\td""#)
    }

    @Test func backspaceAndFormFeed_useShortEscapes() {
        #expect("a\u{08}b\u{0C}c".toJSStringLiteral() == #""a\bb\fc""#)
    }

    @Test func otherControlCharacters_useUnicodeEscapes() {
        #expect("a\u{00}b\u{1F}c\u{7F}".toJSStringLiteral() == #""a\u0000b\u001fc\u007f""#)
    }

    @Test func lineAndParagraphSeparators_areEscaped() {
        #expect("a\u{2028}b\u{2029}c".toJSStringLiteral() == #""a\u2028b\u2029c""#)
    }

    @Test func nonASCIIAndEmoji_passThroughUnchanged() {
        #expect("Zürich 東京 🗺️".toJSStringLiteral() == "\"Zürich 東京 🗺️\"")
    }

    @Test func forwardSlash_isNotEscaped() {
        #expect("https://example.com/a".toJSStringLiteral() == #""https://example.com/a""#)
    }

    @Test func injectionPayload_staysOneLiteral() {
        #expect("'); alert(1); ('".toJSStringLiteral() == #""'); alert(1); ('""#)
        #expect("\"); alert(1); (\"".toJSStringLiteral() == #""\"); alert(1); (\"""#)
    }

    @Test func stringArray_encodesEachElement() {
        #expect(["a", tricky].toJSArrayLiteral() == "[\"a\",\(trickyLiteral)]")
        #expect([String]().toJSArrayLiteral() == "[]")
    }

    // MARK: - Command contracts

    @Test func addTextPopup_escapesText() {
        let popup = MTTextPopup(
            coordinates: CLLocationCoordinate2D(latitude: 10.0, longitude: 20.0),
            text: tricky,
            offset: 0
        )

        let js = AddTextPopup(popup: popup).toJS()

        #expect(js.contains(".setText(\(trickyLiteral))"))
        #expect(!js.contains("setText('"))
    }

    @Test func markerPopup_escapesText() {
        let popup = MTTextPopup(
            coordinates: CLLocationCoordinate2D(latitude: 10.0, longitude: 20.0),
            text: tricky,
            offset: 0
        )
        let marker = MTMarker(coordinates: CLLocationCoordinate2D(latitude: 10.0, longitude: 20.0), popup: popup)

        let js = AddMarker(marker: marker).toJS()

        #expect(js.contains(".setText(\(trickyLiteral))"))
    }

    @Test func setTextToTextPopup_escapesText() {
        let popup = MTTextPopup(
            coordinates: CLLocationCoordinate2D(latitude: 10.0, longitude: 20.0),
            text: "",
            offset: 0
        )

        #expect(
            SetTextToTextPopup(popup: popup, text: tricky).toJS()
                == "window.\(popup.identifier).setText(\(trickyLiteral));"
        )
    }

    @Test func removeLayer_escapesLayerId() {
        let layer = MTFillLayer(identifier: tricky, sourceIdentifier: "source")

        #expect(RemoveLayer(layer: layer).toJS() == "\(MTBridge.mapObject).removeLayer(\(trickyLiteral));")
    }

    @Test func setFilter_escapesLayerId() {
        let js = SetFilter(layerId: tricky, filter: .bool(true)).toJS()

        #expect(js == "\(MTBridge.mapObject).setFilter(\(trickyLiteral), true);")
    }

    @Test func removeSource_escapesSourceId() {
        let source = MTGeoJSONSource(identifier: tricky, jsonString: "{}")

        #expect(RemoveSource(source: source).toJS() == "\(MTBridge.mapObject).removeSource(\(trickyLiteral));")
    }

    @Test func addSource_escapesSourceId() {
        let source = MTGeoJSONSource(identifier: tricky, jsonString: "{}")

        let js = AddSource(source: source).toJS()

        #expect(js.hasPrefix("\(MTBridge.mapObject).addSource(\(trickyLiteral), "))
    }

    @Test func setPaintProperty_escapesLayerIdAndName() {
        let js = SetPaintProperty(layerId: tricky, name: tricky, value: .string(tricky)).toJS()

        #expect(
            js == "\(MTBridge.mapObject).setPaintProperty(\(trickyLiteral), \(trickyLiteral), \(trickyLiteral));"
        )
    }

    @Test func controlId_isEscaped() {
        #expect(
            HasControl(id: tricky).toJS()
                == "(window[\(trickyLiteral)] !== undefined && \(MTBridge.mapObject).hasControl(window[\(trickyLiteral)]));"
        )
    }
}
