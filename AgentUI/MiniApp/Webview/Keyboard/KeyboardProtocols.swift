//
//  KeyboardProtocols.swift
//  FileEditor
//
//  Created by Ran Jun on 09/01/2026.
//

import UIKit

// MARK: - BottomPickerProtocol
protocol BottomPickerProtocol: UIView {
    var delegate: BottomPickerDelegate? { get set }
    func show()
    func hide(completion: (() -> Void)?)
}

// MARK: - KeyboardToolbarDelegate
protocol KeyboardToolbarDelegate: AnyObject {
    func toolbarButtonTapped(key: String)
}

// MARK: - BottomPickerDelegate
protocol BottomPickerDelegate: AnyObject {
    func bottomPickerDidSelectItem(key: String, value: String?)
    func bottomPickerDidCancel()
}
