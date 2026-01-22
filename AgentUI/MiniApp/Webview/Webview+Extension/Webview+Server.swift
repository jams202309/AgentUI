////
////  Webview+Server.swift
////  FileEditor
////
////  Created by Ran Jun on 12/01/2026.
////
//import GCDWebServer
//internal import WebKit
//
//extension WebViewController: GCDWebServerDelegate {
//    func startServer() {
//        if self.webServer == nil { self.webServer = GCDWebServer() }
//        guard !(self.webServer?.isRunning ?? false) else { return }
////        self.clearWebCache()
//        self.webServer?.delegate = self
//        
//        let appPath = "\(NSHomeDirectory())/Documents/\(API.FileDirectory.pkg)/\(String(self.appId).toMd5)"
//        // 1. 添加静态资源目录
//        self.webServer?.addGETHandler(forBasePath: "/", directoryPath: appPath, indexFilename: nil, cacheAge: 3600, allowRangeRequests: true)
//        
//        // 2. 添加 fallback 处理，拦截所有未匹配的路径，返回 index.html
//        webServer?.addHandler(forMethod: "GET", pathRegex: ".*", request: GCDWebServerRequest.self) { request in
//            let indexPath = (appPath as NSString).appendingPathComponent("index.html")
//            if let data = try? Data(contentsOf: URL(fileURLWithPath: indexPath)) {
//                return GCDWebServerDataResponse(data: data, contentType: "text/html")
//            } else {
//                return GCDWebServerResponse(statusCode: 404)
//            }
//        }
//        
//        // 3. 启动服务器
//        do {
//            try self.webServer?.start(options: [GCDWebServerOption_Port: 12008,
//                                                GCDWebServerOption_BindToLocalhost: true,
//                                                GCDWebServerOption_AutomaticallySuspendInBackground: true,
//                                                GCDWebServerOption_ConnectedStateCoalescingInterval: 1])
//        } catch _ {
//            self.startServer()
//        }
//    }
//    public func webServerDidDisconnect(_ server: GCDWebServer) {
//        debugPrint("server--小程序模拟服务器断开连接")
//        self.startServer()
//    }
//    public func webServerDidCompleteBonjourRegistration(_ server: GCDWebServer) {
//        debugPrint("server--小程序模拟服务器Bonjour注册")
//        
////        let str = "\(self.webServer?.serverURL?.absoluteString ?? "")\(String(AppID.loadingAppId).toMd5)";
////        guard let url = URL(string: str) else { return }
////        let request = URLRequest(url: url, cachePolicy: URLRequest.CachePolicy.returnCacheDataElseLoad, timeoutInterval: 60)
////        self.webview.load(request)
//    }
//    public func webServerDidStop(_ server: GCDWebServer) {
//        debugPrint("server--小程序模拟服务器停止")
//    }
//    public func webServerDidConnect(_ server: GCDWebServer) {
//        debugPrint("server--小程序模拟服务器开始链接")
//    }
//    public func webServerDidStart(_ server: GCDWebServer) {
//        debugPrint("server--小程序模拟服务器启动成功")
//        let str = "\(self.webServer?.serverURL?.absoluteString ?? "")\(String(AppID.loadingAppId).toMd5)/index.html";
//        guard let url = URL(string: str) else { return }
//        let request = URLRequest(url: url, cachePolicy: URLRequest.CachePolicy.returnCacheDataElseLoad, timeoutInterval: 60)
//        self.webview.load(request)
////        let urlString = "\(self.webServer?.serverURL?.absoluteString ?? "")\(String(AppID.loadingAppId).toMd5)/index.html";
////        if let url = URL(string: urlString) {
////            let request = URLRequest(url: url, cachePolicy: URLRequest.CachePolicy.returnCacheDataElseLoad, timeoutInterval: 60)
////            self.webview.load(request)
////        }
//        debugPrint("server--小程序模拟服务器启动成功\(str)")
//    }
//    public func webServerDidUpdateNATPortMapping(_ server: GCDWebServer) {
//        debugPrint("server--小程序模拟服务器更新NATPort")
//    }
//}
