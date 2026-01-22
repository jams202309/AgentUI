//
//  WebView+Receive.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/8/27.
//

import Foundation
internal import WebKit

extension WebViewController: WKScriptMessageHandler {
    enum WebRespType {
        enum Base: String, CaseIterable {
            case update                 = "update"
            case request                = "request"
            case open                   = "open"
            case downloadApp            = "downloadApp"
            case back                   = "back"
            case openWeb                = "open.web"
            case openApp                = "open.app"
            case checkApp               = "check.app"
            case soundPreload           = "sound.preload"
            case openCamera             = "open.camera"
            case openPhotos             = "open.photos"
            case checkAppStore          = "check.store"
        }
        //需要手动注册的方法
        public static var needRegistTypeValue: [String] {
            let allTypes: [[String]] = [Base.allCases.map(\.rawValue)];
            return allTypes.flatMap { $0 }
        }
        case base(Base)
        init?(name: String) {
            if Base.allCases.map(\.rawValue).contains(name) {
                self = .base(Base(rawValue: name)!)
            } else {
                return nil
            }
        }
    }
    enum WebPromptType: String {
        case logout                 = "logout"
        case loaded                 = "loaded"
        case keyboardFollow         = "keyboard.follow"
        case storageGet             = "storage.get"
        case storageSet             = "storage.set"
        case storageRemove          = "storage.remove"
        case statusBar              = "statusBar"
        case version                = "version"
        case checkAppExist          = "checkAppExist"
        case localVersion           = "localVersion"
        case appInfo                = "appInfo"
        case safeArea               = "safeArea"
        case soundPlay              = "sound.play"
        case soundStop              = "sound.stop"
        case soundPause              = "sound.pause"
        case soundClear              = "sound.clear"
        case soundVolme              = "sound.volume"
        case createFileSuccess       = "create.success"
        case createFileProgress      = "create.progress"
        case createFileError         = "create.error"
        case keyboardToolbars        = "keyboard.toolbars"
    }
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        
        guard let respType = WebRespType(name: message.name),
            let body = WebRespData(message.body) else { return }

        self.fromJS(type: respType, body: body)
    }
    
}

