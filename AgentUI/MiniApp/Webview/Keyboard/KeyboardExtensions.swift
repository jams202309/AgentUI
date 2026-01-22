//
//  KeyboardExtensions.swift
//  FileEditor
//
//  Created by Ran Jun on 09/01/2026.
//

import UIKit

// MARK: - UIColor Extension for Hex String
extension UIColor {
    convenience init?(hexString: String) {
        var hexSanitized = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        guard hexSanitized.count == 6 else { return nil }

        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        let red = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgb & 0x0000FF) / 255.0

        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}

// MARK: - Associated Keys for Keyboard
struct KeyboardAssociatedKeys {
    static var keyboardToolbar: UInt8 = 0
    static var bottomPickerView: UInt8 = 1
    static var isShowingBottomPicker: UInt8 = 2
    static var toolbarConstraints: UInt8 = 3
    static var currentKeyboardHeight: UInt8 = 4
    static var keyboardBackgroundView: UInt8 = 5
    static var activePickerButtonKey: UInt8 = 6
}
