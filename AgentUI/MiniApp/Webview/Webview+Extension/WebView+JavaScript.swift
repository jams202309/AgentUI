//
//  WebView+JavaScript.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/9/3.
//

import Foundation
import UIKit

extension WebViewController {
    func fromJS(type:WebRespType, body: WebRespData) {
        switch type {
        case .base(let type):
            switch type {
            case .request:
                self.request(body: body)
            case .update:
                self.update(body: body)
            case .open:
                self.open(body: body)
            case .downloadApp:
                self.downloadApp(body: body)
            case .back:
                self.back(body: body)
            case .openWeb:
                self.openWeb(body: body)
            case .checkApp:
                self.canOpenApp(body: body)
            case .openApp:
                self.openApp(body: body)
            case .soundPreload:
                self.soundPreload(body: body)
            case .openCamera:
                self.openCamera(body: body)
            case .openPhotos:
                self.openPhotos(body: body)
            case .checkAppStore:
                self.checkAppStore(body: body)
            }
        }
    }
    func fromJS(type: WebPromptType, body: Any) -> String? {
        switch type {
        case .logout:
            return self.logout()
        case .storageGet:
            return getItem(body: body)
        case .storageSet:
            setItem(body: body)
        case .storageRemove:
            removeItem(body: body)
        case .statusBar:
            return changeStatusStyle(body: body)
        case .version:
            return ControllerManager.shared.getLocalVersion(appId: self.appId)
        case .checkAppExist:
            return self.checkAppExist(body: body)
        case .localVersion:
            return self.getAppLocalVersion(body: body)
        case .appInfo:
            return self.getAppInfo()
        case .safeArea:
            return self.getSafeArea()
        case .soundPlay:
            self.soundPlay(body: body)
        case .soundStop:
            self.soundStop(body: body)
        case .soundPause:
            self.soundPause(body: body)
        case .soundClear:
            self.soundClear(body: body)
        case .soundVolme:
            self.soundVolume(body: body)
        case .keyboardFollow:
            self.keyboardFollow(body: body)
        case .createFileSuccess:
            self.successCallback(body: body)
        case .createFileProgress:
            self.progressCallback(body: body)
        case .createFileError:
            self.errorCallback(body: body)
        case .keyboardToolbars:
            self.keyboardToolbars = body as? [[String : Any]]
            updateKeyboardToolbar()
        case .loaded:
            self.loaded()
        }
        return nil
    }
}
