//
// Copyright (c) 2025, MapTiler
// All rights reserved.
// SPDX-License-Identifier: BSD 3-Clause
//

import Foundation

package struct RemoveImage: MTCommand {
    var name: String

    package func toJS() -> JSString {
        return "\(MTBridge.mapObject).style.removeImage(\(name.toJSStringLiteral()));"
    }
}
