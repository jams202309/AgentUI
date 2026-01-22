//
//  WebView+Open.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/9/5.
//

import Foundation
import UIKit

extension WebViewController {
    func checkAppExist(body: Any) -> String? {
        if let appId = body as? Int64 {
            let fileManager = FileManager.default
            let filePath:String = self.updateDirectory + "\(String(appId).toMd5)"
            let exist = fileManager.fileExists(atPath: filePath)
            return exist ? "1":"0"
        }
        return "0"
    }
    func open(body: WebRespData) {
        let model = AppModel(body: body.data)
        
        let controller = ControllerManager.shared.getController(appId: model.appId)
        
        self.navigationController?.pushViewController(controller, animated: true)
    }
    func getAppLocalVersion(body: Any) -> String {
        if let appId = body as? Int64 {
            return ControllerManager.shared.getLocalVersion(appId: appId)
        }
        return ""
    }
    func back(body: WebRespData) {
        tempModel?.backData = body.data

        // 尝试多种退出方式
        if let navigationController = navigationController {
            // 方式1: 通过 navigationController pop
            navigationController.popViewController(animated: true)
        } else if let presentingViewController = presentingViewController {
            // 方式2: 如果是通过 present 弹出的,使用 dismiss
            presentingViewController.dismiss(animated: true)
        } else {
            // 方式3: 直接 dismiss (适用于 modal presentation)
            dismiss(animated: true)
        }
    }
    func openWeb(body: WebRespData) {
//        let controller = WebViewController(appId: body.data["id"] as! Int64, cache: false) { data in
//            var resp = AppJSModel(handle: body.handleId)
//            resp.data = data ?? ""
//            self.send(with: resp)
//        }
//        self.navigationController?.pushViewController(controller, animated: true)
    }
    func canOpenApp(body: WebRespData) {
        let model = OpenAppModel(body.data)
        var resp = AppJSModel(handle: body.handleId)
        
        if let url = URL(string: model.schemeUrl) {
            resp.data = UIApplication.shared.canOpenURL(url)
            self.send(with: resp)
        }
        //缺少参数
        resp.data = ["code":12001]
        self.send(with: resp)
    }
    func openApp(body: WebRespData) {
        let model = OpenAppModel(body.data)
        var resp = AppJSModel(handle: body.handleId)
        
        if let url = URL(string: model.schemeUrl) {
            if #available(iOS 10, *) {
                UIApplication.shared.open(url, options: [:]) { success in
                    if success {
                        self.send(with: resp)
                    } else {
                        resp.data = ["code":404]
                        self.send(with: resp)
                    }
                }
            } else {
                let success = UIApplication.shared.openURL(url)
                if success {
                    self.send(with: resp)
                } else {
                    resp.data = ["code":404]
                    self.send(with: resp)
                }
            }
        } else {
            //缺少参数
            resp.data = ["code":12001]
            self.send(with: resp)
        }
    }
}
