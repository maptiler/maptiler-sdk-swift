import Foundation

struct PopupOptions: Codable {
    let offset: Double
    let closeButton: Bool
    let closeOnClick: Bool
    let closeOnMove: Bool
    let focusAfterOpen: Bool
}

let options = PopupOptions(offset: 0.0, closeButton: false, closeOnClick: false, closeOnMove: true, focusAfterOpen: false)
let data = try! JSONEncoder().encode(options)
print(String(data: data, encoding: .utf8)!)
