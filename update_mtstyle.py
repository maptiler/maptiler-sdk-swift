import re

def generate_methods(prop):
    method = f"get{prop}"
    methods = f"""
    /// Returns {prop.lower()} of the current reference style.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func {method}ForCurrentReferenceStyle(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {{
        mapView.{method}(for: referenceStyle, completionHandler: completionHandler)
    }}

    /// Returns {prop.lower()} of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get {prop.lower()}.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func {method}(
        for referenceStyle: MTMapReferenceStyle,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {{
        mapView.{method}(for: referenceStyle, completionHandler: completionHandler)
    }}

    /// Returns {prop.lower()} of the current style variant, if it exists.
    ///   - Parameters:
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func {method}ForCurrentStyleVariant(completionHandler: ((Result<String, MTError>) -> Void)? = nil) {{
        guard let styleVariant else {{
            completionHandler?(.failure(MTError.bridgeNotLoaded))
            return
        }}

        mapView.{method}(for: styleVariant, completionHandler: completionHandler)
    }}

    /// Returns {prop.lower()} for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get {prop.lower()}.
    ///     - completionHandler: A handler block to execute when function finishes.
    @available(iOS, deprecated: 16.0, message: "Prefer the async version for modern concurrency handling")
    public func {method}(
        for styleVariant: MTMapStyleVariant,
        completionHandler: ((Result<String, MTError>) -> Void)? = nil
    ) {{
        mapView.{method}(for: styleVariant, completionHandler: completionHandler)
    }}
"""
    return methods

def generate_async_methods(prop):
    method = f"get{prop}"
    methods = f"""
    /// Returns {prop.lower()} of the current reference style.
    public func {method}ForCurrentReferenceStyle() async -> String {{
        await withCheckedContinuation {{ continuation in
            {method}ForCurrentReferenceStyle {{ result in
                switch result {{
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }}
            }}
        }}
    }}

    /// Returns {prop.lower()} of the provided reference style.
    /// - Parameters:
    ///     - referenceStyle:  Reference style for which to get {prop.lower()}.
    public func {method}(for referenceStyle: MTMapReferenceStyle) async -> String {{
        await withCheckedContinuation {{ continuation in
            {method}(for: referenceStyle) {{ result in
                switch result {{
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }}
            }}
        }}
    }}

    /// Returns {prop.lower()} of the current style variant, if it exists.
    public func {method}ForCurrentStyleVariant() async -> String? {{
        await withCheckedContinuation {{ continuation in
            {method}ForCurrentStyleVariant {{ result in
                switch result {{
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }}
            }}
        }}
    }}

    /// Returns {prop.lower()} for the provided style variant.
    /// - Parameters:
    ///     - styleVariant:  Style variant for which to get {prop.lower()}.
    public func {method}(for styleVariant: MTMapStyleVariant) async -> String {{
        await withCheckedContinuation {{ continuation in
            {method}(for: styleVariant) {{ result in
                switch result {{
                case .success(let result):
                    continuation.resume(returning: result)
                case .failure:
                    continuation.resume(returning: "")
                }}
            }}
        }}
    }}
"""
    return methods

with open("Sources/MapTilerSDK/Map/Style/MTStyle.swift", "r") as f:
    content = f.read()

props = ["Description", "FullName", "ImageURL", "ExpandedStyleURL", "Type"]
methods_str = ""
async_methods_str = ""
for p in props:
    methods_str += generate_methods(p)
    async_methods_str += generate_async_methods(p)

content = content.replace("    // MARK: - Utilities", methods_str + "    // MARK: - Utilities")
content = content.replace("    /// Adds a source to the map.", async_methods_str + "    /// Adds a source to the map.", 1)

with open("Sources/MapTilerSDK/Map/Style/MTStyle.swift", "w") as f:
    f.write(content)

