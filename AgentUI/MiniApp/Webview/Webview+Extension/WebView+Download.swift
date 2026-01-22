//
//  WebView+Download.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/8/27.
//

import Foundation
import Alamofire
internal import WebKit
import ZipArchive


var LocalBundle: [Int64:String] = [
    AppID.loadingAppId: "loading",
    AppID.uploaderAppId: "uploader",
    AppID.docxEditorId: "docx"
    
]
extension WebViewController {
    
    func checkLoad() {
        if self.isDebug {
            let str = "http://localhost:3003"
            guard let url = URL(string: str) else { return }
            let request = URLRequest(url: url, cachePolicy: URLRequest.CachePolicy.returnCacheDataElseLoad, timeoutInterval: 60)
            self.webview.load(request)
        } else {
            if let intSource = LocalBundle[self.appId] {
                self.loadMiniApp(appId: self.appId, initSource: intSource)
            } else {
                self.loadMiniApp(appId: AppID.loadingAppId, initSource: "loading")
            }
        }
    }
    func loadMiniApp(appId: Int64, initSource: String) {
        let fileManager = FileManager.default
        let filePath:String = self.updateDirectory + "\(String(appId).toMd5)"
        let exist = fileManager.fileExists(atPath: filePath)
        if exist {
            self.loadLocal(directory: filePath, appId: appId)
        } else {
            self.unzipLocalZip(appId: appId, zipFile: initSource)
        }
        // 默认检测加载界面的更新
        self.checkUpdate(appId: appId);
    }
    func unzipLocalZip(appId: Int64, zipFile: String) {
        // 获取 assets.bundle 路径
        guard let bundlePath = Bundle.main.path(forResource: "assets", ofType: "bundle"),
              let assetsBundle = Bundle(path: bundlePath) else {
            print("assets.bundle 不存在")
            return
        }

        // 从 assets.bundle 中获取 loading.zip 文件路径
        guard let zipPath = assetsBundle.path(forResource: zipFile, ofType: "zip") else {
            print("assets.bundle 中的 loading.zip 文件不存在")
            return
        }

        // 设置解压目标目录
        let fileDir = NSHomeDirectory() + "/Documents/" + API.FileDirectory.pkg
        let unzipDir = "\(fileDir)\(String(appId).toMd5)"

        // 检查解压目录是否已存在
        let fileManager = FileManager.default
        if fileManager.fileExists(atPath: unzipDir) {
            // 如果目录已存在，先删除旧目录
            do {
                try fileManager.removeItem(atPath: unzipDir)
                print("已删除旧的解压目录")
            } catch {
                print("删除旧目录失败: \(error.localizedDescription)")
                return
            }
        }

        // 确保父目录存在
        if !fileManager.fileExists(atPath: fileDir) {
            do {
                try fileManager.createDirectory(atPath: fileDir, withIntermediateDirectories: true, attributes: nil)
                print("创建解压父目录成功")
            } catch {
                print("创建解压父目录失败: \(error.localizedDescription)")
                return
            }
        }

        // 解压文件
        SSZipArchive.unzipFile(atPath: zipPath, toDestination: unzipDir, progressHandler: nil) { (path, succeeded, error) in
            if succeeded {
                print("解压 loading.zip 成功，路径: \(unzipDir)")
                // 解压成功后，可以加载本地文件
                self.loadLocal(directory: unzipDir, appId: appId)
            } else {
                print("解压 loading.zip 失败: \(error?.localizedDescription ?? "未知错误")")
            }
        }
    }
    func checkUpdate(appId: Int64) {
        let parameters: [String: Any] = [
            "method": "pkg.app.check.update",
            "app_id": appId
        ]
        
        print("检测更新")

        let localVersion = ControllerManager.shared.getLocalVersion(appId: appId)
        AF.request(API.URL.pkg, method: .get, parameters: parameters, headers: HTTPHeaders(["Content-Type": "application/json; charset=utf-8"]))
            .responseDecodable(of: AppUpdateResponse.self) { response in
                switch response.result {
                case .success(let updateResponse):
                    if updateResponse.code == 0, let data = updateResponse.data {
                        let remoteVersion = data.version
                        // Compare remote version with local version
                        if localVersion.isEmpty || (!remoteVersion.isEmpty && remoteVersion != localVersion) {
                            print("有更新")
                            // New version available, trigger download
                            let model = AppModel(updateData: data)
                            self.download(handleId: "checkUpdate", model: model, host: API.URL.filePkgs)
                        } else {
                            print("不需要更新")
                        }
                    } else {
                        print("不需要更新2")
                    }
                case .failure(let error):
                    print("Failed to check update: \(error.localizedDescription)")
                }
            }
    }
    func loadLocal(directory: String, appId: Int64) {
        if self.hasLoad {
            //通知react有新版本加载，重新加载
            return
        }
        self.hasLoad = true
        let urlString = ControllerManager.shared.getLocalServerUrl(appId: appId)
        if let url = URL(string: urlString) {
            let request = URLRequest(url: url, cachePolicy: URLRequest.CachePolicy.returnCacheDataElseLoad, timeoutInterval: 60)
            self.webview.load(request)
        }
        print("load web: \(urlString)")
    }
    func loadBundle() {
        if self.hasLoad {
            //通知react有新版本加载，重新加载
            return
        }
        self.hasLoad = true
        
        let bundlePath = Bundle.main.bundlePath
        let path = "file://\(bundlePath)/\(self.bundleDirectory)/index.html"
        guard let url = URL(string: path) else { return }
        let request = URLRequest(url: url)
        self.webview.load(request)
        print("load bundle web: \(path)")
    }
    func download(handleId: String, model: AppModel, host: String) {
        /*ControllerManager.shared.download(model: model, localVersion: self.localVersion, host: host) {*/
        let localVersion = ControllerManager.shared.getLocalVersion(appId: model.appId)
        ControllerManager.shared.download(model: model, localVersion: localVersion, host: host) {
            progerss in
            print("%d", progerss)
            if !handleId.isEmpty {
                self.sendToWebEvent(event: handleId, data: ["progerss":progerss])
            }
        } completion: { result in
            print("更新成功")
            if !handleId.isEmpty {
                var resp = AppJSModel(handle: handleId)
                switch result {
                case .success(let code):
                    self.localVersion = ControllerManager.shared.getLocalVersion(appId: model.appId)
                    resp.code = code==0 ? 200:0
                case .failure(let msg):
                    resp.data = msg
                    resp.msg = msg
                }
                self.send(with: resp)
            }
        }
    }
    func update(body: WebRespData) {
        let model = AppModel(body: body.data)
        self.download(handleId: body.handleId, model: model, host: body.data["update_host"] as? String ?? "")
    }
    func downloadApp(body: WebRespData) {
        let model = AppModel(body: body.data)
        let localVersion = ControllerManager.shared.getLocalVersion(appId: model.appId)
        ControllerManager.shared.download(model: model, localVersion: localVersion, host: body.data["update_host"] as? String ?? "") { progerss in
            print("%d", progerss)
            self.sendToWebEvent(event: body.handleId, data: ["progerss":progerss])
        } completion: { result in
            var resp = AppJSModel(handle: body.handleId)
            switch result {
            case .success(let code):
                resp.data = code==0 ? 200:0
            case .failure(let msg):
                resp.data = msg
                resp.msg = msg
            }
            self.send(with: resp)
        }
    }
}
