//
//  ControllerManager.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/8/27.
//

import Foundation
internal import WebKit
import Alamofire
import ZipArchive
import GCDWebServer

class ControllerManager: NSObject {
    private var cacheController: [WebViewController] = []
    private var maxCacheCount: Int = 5
    private var cacheTime = 1800
    
    static let shared: ControllerManager = {
        let mg =  ControllerManager()
        mg.startServer()
        return mg
    }()
    var appInitScript:String = ""
    var appInitCss: String = ""
    override init() {
        super.init()
        if let path = Bundle.main.path(forResource: "co.min", ofType: "js", inDirectory: "appScript/") {
            do {
                let content = try String.init(contentsOfFile: path, encoding: .utf8)
                self.appInitScript = content
            } catch {
                print("content error")
            }
        }
        if let path = Bundle.main.path(forResource: "co.css", ofType: "js", inDirectory: "appScript/") {
            do {
                let content = try String.init(contentsOfFile: path, encoding: .utf8)
                self.appInitCss = content
            } catch {
                print("content error")
            }
        }
    }
    //init js css
    
    //static server
    private var webServer: GCDWebServer?
    private var appServerPort: UInt = 20018
    private var webServerPath: String = ""
    func startServer() {
        
        if self.webServer == nil { self.webServer = GCDWebServer() }
        guard !(self.webServer?.isRunning ?? false) else { return }
        self.clearWebCache()
        self.webServer?.delegate = self
        
        self.webServerPath = NSHomeDirectory() + "/Documents/" + API.FileDirectory.pkg
        // 1. 添加静态资源目录
        self.webServer?.addGETHandler(forBasePath: "/", directoryPath: self.webServerPath, indexFilename: nil, cacheAge: 3600, allowRangeRequests: true)
        
//        // 2. 添加 fallback 处理，拦截所有未匹配的路径，返回 index.html
//        webServer?.addHandler(forMethod: "GET", pathRegex: ".*", request: GCDWebServerRequest.self) { request in
//            let indexPath = ("\(NSHomeDirectory() + "/Documents/" + API.FileDirectory.pkg + "\(String(1).toMd5)")" as NSString).appendingPathComponent("index.html")
//            if let data = try? Data(contentsOf: URL(fileURLWithPath: indexPath)) {
//                return GCDWebServerDataResponse(data: data, contentType: "text/html")
//            } else {
//                return GCDWebServerResponse(statusCode: 404)
//            }
//        }
        
        // 3. 启动服务器
        do {
            try self.webServer?.start(options: [GCDWebServerOption_Port: appServerPort,
                                                GCDWebServerOption_BindToLocalhost: true,
                                                GCDWebServerOption_AutomaticallySuspendInBackground: true,
                                                GCDWebServerOption_ConnectedStateCoalescingInterval: 1])
        } catch _ {
            self.startServer()
        }
    }
    func startAppServer(appId: Int64) {
        let appPath = "\(NSHomeDirectory())/Documents/\(API.FileDirectory.pkg)\(String(appId).toMd5)"

        self.webServer?.addGETHandler(forBasePath: "/", directoryPath: appPath, indexFilename: nil, cacheAge: 3600, allowRangeRequests: true)
    }
    
    func stopServer() {
        if self.webServer?.isRunning ?? true {
            self.webServer?.stop()
            self.webServer?.delegate = nil
        }
    }
    func getLocalServerUrl(appId: Int64) -> String {
        if let bonjourServerURL = self.webServer?.bonjourServerURL?.absoluteString {
//            return "\(bonjourServerURL)\(String(appId).toMd5)"
            return "\(bonjourServerURL)\(String(appId).toMd5)/index.html"
        } else if let serverURL = self.webServer?.serverURL?.absoluteString {
//            return "\(serverURL)\(String(appId).toMd5)"
            return "\(serverURL)\(String(appId).toMd5)/index.html"
        } else {
            return "file://\(self.webServerPath)\(String(appId).toMd5)/index.html"
        }
    }
    func getAssetUrl(appId: Int64, filePath: String) -> String {
        return "\(self.webServerPath)\(String(appId).toMd5)/\(filePath)"
    }
    
    func getController(appId: Int64, _options: [String:Any]? = nil) -> WebViewController {
        for i in 0..<self.cacheController.count where self.cacheController[i].appId == appId {
            let controller = self.cacheController[i]
            self.cacheController.remove(at: i)
            if -Int32(controller.startCreateTime.timeIntervalSinceNow) < self.cacheTime {
                self.cacheController.insert(controller, at: 0)
                return controller
            }
            self.clearWebCache()
            break
        }
        let controller = WebViewController(appId: appId, cache: true, options: _options);

        return controller;
    }
    func clearWebCache() {
        let types = WKWebsiteDataStore.allWebsiteDataTypes()
        let dataForm = Date(timeIntervalSince1970: 0)
        WKWebsiteDataStore.default().removeData(ofTypes: types, modifiedSince: dataForm) {
            debugPrint("---清除完成----")
        }
    }
    func addControllerToCache(controller: WebViewController) {
        for (index, item) in self.cacheController.enumerated() where item.appId == controller.appId {
            self.cacheController.remove(at: index)
            break
        }
        
        self.cacheController.insert(controller, at: 0)
        if self.cacheController.count > self.maxCacheCount {
            self.cacheController.remove(at: self.cacheController.count-1)
        }
    }
    func getEditorController(docId: String, appId: Int64) -> WebViewController {
        let controller = self.getController(appId: appId, _options: ["doc_id": docId])
        controller.modalPresentationStyle = .fullScreen
        return controller
    }
    func getLocalVersion(appId: Int64) -> String {
        let version = UserDefaults.standard.string(forKey: "version_\(appId)")
//        if appId == AppID.mainAppId {
//            return version ?? AppID.mainInitVersion
//        }
        return version ?? ""
        
    }
    func updateLocalVersion(appId: Int64, version: String) {
        UserDefaults.standard.set(version, forKey: "version_\(appId)")
    }
    func compareVersion(nowVersion:String, newVersion:String) -> Bool {
        //check newVersion > nowVersion
        if nowVersion.isEmpty {
            return true
        }
        if newVersion.isEmpty {
            return false
        }
        if (newVersion == nowVersion) {
            return true
        }
        let nowArray = nowVersion.split(separator: ".")
        let newArray = newVersion.split(separator: ".")
        let big = nowArray.count > newArray.count ? newArray.count : nowArray.count
        for index in 0...big - 1 {
            let first = nowArray[index]
            let second = newArray[index]
            if Int(first)! < Int(second)!  {
                return true
            }
        }
        return false
    }
    func download(model: AppModel,
                  localVersion: String,
                  host: String,
                  responseProgress: @escaping ((Int) -> Void),
                  completion: @escaping (BaseResult<Int, String>) -> Void) {
        if model.appId <= 0 {
            completion(.failure("id error"))
            return
        }
        let fileDir = NSHomeDirectory() + "/Documents/" + API.FileDirectory.pkg
        let unzipDir = "\(fileDir)\(String(model.appId).toMd5)"
        var _localVersion = localVersion
        if FileManager.default.fileExists(atPath: unzipDir) != true {
            _localVersion = ""
        }
        if !compareVersion(nowVersion: _localVersion, newVersion: model.version) {
            //没有新版本，不需要更新
            completion(.success(0))
            return
        }
        var url: String = "", md5: String = ""
        var isIncremental: Bool = false
        if compareVersion(nowVersion: model.minVersion, newVersion: _localVersion) {
            //本地版本大于嘴笑版本  minVersion < localVersion < bestVersion 增量更新
            let dirMd5 = "\(model.appId)\(model.version)".toMd5
            md5 = "\(model.appId)\(model.version)\(_localVersion)".toMd5
            url = host + "/"  + dirMd5 + "/" + md5 + ".zip"
            isIncremental = true
        } else {
            //本地版本小于等于最小版本 _localVersion <= minVersion < bestVersion 全量更新
            md5 = "\(model.appId)\(model.version)".toMd5
            url = host + "/"  + md5 + "/" + md5 + ".zip"
        }
        
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let path =  API.FileDirectory.pkg + "\(md5).zip"
        let fileURL = documentsURL.appendingPathComponent(path)
        
        let destination: DownloadRequest.Destination = { _, _ in
            return (fileURL, [.removePreviousFile, .createIntermediateDirectories])
        }
//        url = "http://localhost:4003/归档.zip"
        AF.download(url, to: destination).downloadProgress { progress in
            responseProgress(Int(progress.fractionCompleted*100))
        }.responseData { response in
            switch response.result {
            case .success(_):
                let filePath = fileURL.relativePath
                SSZipArchive.unzipFile(atPath: filePath, toDestination: unzipDir, progressHandler: nil, completionHandler: { (path, succeeded, error) in
                    if  succeeded {
                        self.removeTempFile(filePath: path)
                        self.checkManifest(appPath: unzipDir)
                        completion(.success(0))
                        print("更新完成")
                        self.updateLocalVersion(appId: model.appId, version: model.version)
                    } else {
                        self.removeTempFile(filePath: fileURL.relativePath)
                        if isIncremental {
                            self.download(model: model, localVersion: "", host: host, responseProgress: responseProgress, completion: completion)
                        } else {
                            completion(.failure(error?.localizedDescription ?? ""))
                        }
                    }
                })
            case .failure(let error):
                if isIncremental {
                    self.download(model: model, localVersion: "", host: host, responseProgress: responseProgress, completion: completion)
                } else {
                    completion(.failure(error.localizedDescription))
                }
                
            }
        }
    }
    func checkManifest(appPath: String) {
        let versionPath = "/\(appPath)/ss_manifest.json"
        guard FileManager.default.fileExists(atPath: versionPath) else { return }
        guard let versionData = try? Data(contentsOf: URL(fileURLWithPath: versionPath)) else { return }
        guard let jsonObj: Any = try? JSONSerialization.jsonObject(with: versionData, options: JSONSerialization.ReadingOptions.allowFragments) else { return }
        guard let param = jsonObj as? [String: Any] else {return}
        guard let ary = param["delete"] as? [String] else {return}

        let path = "\(appPath)/"
        ary.forEach { file in
            let filePath = path + file
            self.removeTempFile(filePath: filePath)
        }
        let filePath = path + "ss_manifest.json"
        self.removeTempFile(filePath: filePath)
    }
    func removeTempFile(filePath: String) {
        do {
            try FileManager.default.removeItem(atPath: filePath)
        } catch {
            debugPrint("remove file error")
        }
    }
}


extension ControllerManager: GCDWebServerDelegate {
    public func webServerDidDisconnect(_ server: GCDWebServer) {
        debugPrint("--小程序模拟服务器断开连接")
        self.startServer()
    }
    public func webServerDidCompleteBonjourRegistration(_ server: GCDWebServer) {
        debugPrint("--小程序模拟服务器Bonjour注册")
    }
    public func webServerDidStop(_ server: GCDWebServer) {
        debugPrint("--小程序模拟服务器停止")
    }
    public func webServerDidConnect(_ server: GCDWebServer) {
        debugPrint("--小程序模拟服务器开始链接")
    }
    public func webServerDidStart(_ server: GCDWebServer) {
        debugPrint("--小程序模拟服务器启动成功")
    }
    public func webServerDidUpdateNATPortMapping(_ server: GCDWebServer) {
        debugPrint("--小程序模拟服务器更新NATPort")
    }
}
