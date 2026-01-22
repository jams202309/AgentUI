//
//  Webview+AV.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/10/4.
//

import Foundation

extension WebViewController {
    func soundPlay(body: Any) {
        if let data = body as? [String:Any] {
            if let src = data["src"] as? String {
                let loop = data["loop"] as? Bool ?? false
                let filePath = ControllerManager.shared.getAssetUrl(appId: self.appId, filePath: src)
                self.musicTools?.play(src: filePath, loop:loop)
            }
        }
    }
    func soundStop(body: Any) {
        if let src = body as? String {
            let filePath = ControllerManager.shared.getAssetUrl(appId: self.appId, filePath: src)
            self.musicTools?.stop(src: filePath)
        }
    }
    func soundPreload(body: WebRespData) {
        
    }
    func soundPause(body: Any) {
        if let src = body as? String {
            let filePath = ControllerManager.shared.getAssetUrl(appId: self.appId, filePath: src)
            self.musicTools?.pause(src: filePath)
        }
    }
    func soundClear(body: Any) {
        if let src = body as? String {
            self.musicTools?.removeCache(src: src)
        } else if let src = body as? [String] {
            self.musicTools?.removeCache(srcs: src)
        } else {
            self.musicTools?.removeCache()
        }
    }
    func soundVolume(body: Any) {
        if let data = body as? [String:Any] {
            if let src = data["src"] as? String,
               let volume = data["volume"] as? Float {
                let filePath = ControllerManager.shared.getAssetUrl(appId: self.appId, filePath: src)
                self.musicTools?.changeVolume(src: filePath, volume: volume)
            }
        }
    }
}
