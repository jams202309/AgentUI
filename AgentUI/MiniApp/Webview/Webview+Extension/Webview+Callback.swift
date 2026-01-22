//
//  Webview+Callback.swift
//  FileEditor
//
//  Created by Ran Jun on 04/01/2026.
//

import Foundation

// MARK: - FileCreateDelegate Protocol
protocol FileCreateDelegate: AnyObject {
    func createFileSuccess(body: Any?)
    func createFileProgress(body: Any?)
    func createFileFail(body: Any?)
}

// MARK: - WebViewController Extension
extension WebViewController {

    weak var fileCreateDelegate: FileCreateDelegate? {
        get { return objc_getAssociatedObject(self, &AssociatedKeys.fileCreateDelegate) as? FileCreateDelegate }
        set { objc_setAssociatedObject(self, &AssociatedKeys.fileCreateDelegate, newValue, .OBJC_ASSOCIATION_ASSIGN) }
    }

    func successCallback(body: Any?) {
        if let body = body {
            fileCreateDelegate?.createFileSuccess(body: body)
        } else {
            fileCreateDelegate?.createFileFail(body: body)
        }
    }
    func progressCallback(body: Any?) {
        fileCreateDelegate?.createFileProgress(body: body)
    }
    func errorCallback(body: Any?) {
        fileCreateDelegate?.createFileFail(body: body)
    }

}

// MARK: - Associated Keys
private struct AssociatedKeys {
    static var fileCreateDelegate: UInt8 = 0
}
