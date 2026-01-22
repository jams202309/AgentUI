//
//  WebViewController.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/8/27.
//

import UIKit
internal import WebKit
import Alamofire
import GCDWebServer

///内存管理,使用delegate类防止ViewController不释放
class WeakScriptMessageDelegate: NSObject, WKScriptMessageHandler {
    weak var scriptDelegate: WKScriptMessageHandler?
    init(_ scriptDelegate: WKScriptMessageHandler) {
        self.scriptDelegate = scriptDelegate
        super.init()
    }
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        scriptDelegate?.userContentController(userContentController, didReceive: message)
    }
    deinit {
        debugPrint("secret:destory:WeakScriptMessageDelegate释放了")
    }
}

class WebViewController: UIViewController, UIScrollViewDelegate {
    var bundleDirectory: String = "mainHtml"
    var updateDirectory: String = ""
    var tempDirectory: String = ""
    var keyboardToolbars: [[String: Any]]? = nil
    
    var isDebug: Bool = false
    var hasLoad: Bool = false
    var isCache: Bool = false
    var hasLoadFinish = false
    var localVersion: String = ""
    var options: [String: Any]? = nil
    
    var statusBarStyle: UIStatusBarStyle = .lightContent
    
    var appId: Int64 = 0
    var appModel: AppModel?
    
    var isHasUpdateModel: Bool = false
    var startCreateTime = Date()
    var isKeyboardFollow: Bool = false
    
    
    var webServer: GCDWebServer?
    
    var tempModel: TempModel?
    var musicTools: MusicTools?
    var tempImageCropper: ImageOptions?
    lazy var webview: WKWebView = {
        ///偏好设置
        let preferences = WKPreferences()
//        preferences.javaScriptEnabled = true
        
        let configuration = WKWebViewConfiguration()
        configuration.preferences = preferences
//        configuration.selectionGranularity = .character
        configuration.userContentController = WKUserContentController()
        
        //设置HTML5视频是否允许网页播放 设置为false则会使用本地播放器
        configuration.allowsInlineMediaPlayback = true
        //设置视频是否需要用户手动播放  设置为false则会允许自动播放
        configuration.mediaTypesRequiringUserActionForPlayback = WKAudiovisualMediaTypes(rawValue: 0)
        //设置是否将网页内容全部加载到内存后再渲染
        configuration.suppressesIncrementalRendering = true
        //设置是否允许ariPlay播放
        configuration.allowsAirPlayForMediaPlayback = true
        
//        configuration.mediaTypesRequiringUserActionForPlayback = .all;

        for api in WebRespType.needRegistTypeValue {
            configuration.userContentController.add(WeakScriptMessageDelegate(self), name: api)
        }
        
        let userScript = WKUserScript(source: self.initInfo(), injectionTime: WKUserScriptInjectionTime.atDocumentStart, forMainFrameOnly: true)
        // 注入到configuration配置内
        configuration.userContentController.addUserScript(userScript)
        
        if self.appId > 0 {
            let endUserScript = WKUserScript(source: ControllerManager.shared.appInitCss, injectionTime: WKUserScriptInjectionTime.atDocumentEnd, forMainFrameOnly: true)
            configuration.userContentController.addUserScript(endUserScript)
        }
        
    
//        configuration.preferences.javaScriptCanOpenWindowsAutomatically = true
//        configuration.suppressesIncrementalRendering = true
        
        if #available(iOS 10.0, *) {
            configuration.setValue(true, forKey: "allowUniversalAccessFromFileURLs")
        }
        configuration.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
        
        
        configuration.setURLSchemeHandler(WKURLScheme(), forURLScheme: "pinduoduo")
        
        let temp = WKWebView(frame: CGRect(x: 0, y: 0, width: self.view.frame.size.width, height: self.view.frame.size.height), configuration: configuration)
        temp.uiDelegate = self
        temp.navigationDelegate = self
        temp.hackRemoveInputAccessory()
        if self.appId > 0 {
            temp.scrollView.bounces = false
        }
        temp.scrollView.showsVerticalScrollIndicator = false
        temp.scrollView.scrollsToTop = false
        temp.scrollView.isScrollEnabled = false

        temp.scrollView.delegate = self
        
        return temp
    }()
    func initInfo() -> String {
        let p = ["platform": UIDevice.platform,
                 "model": UIDevice.current.model,
                 "systemVersion": UIDevice.current.systemVersion,
                 "systemName": UIDevice.current.systemName].string
        
        return "window.___platform = 'ios';window.___device=\(p);\(ControllerManager.shared.appInitScript);"
    }
    init(appId: Int64, cache: Bool, options: [String: Any]? = nil) {
        self.appId = appId
        self.updateDirectory = NSHomeDirectory() + "/Documents/" + API.FileDirectory.pkg
        self.tempDirectory = "\(self.updateDirectory)\(String(self.appId).toMd5)/\("temp_file__p".toMd5)/"
        self.options = options
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupKeyboardToolbar()

        self.musicTools = MusicTools()
        self.navigationController?.setToolbarHidden(true, animated: false)
        self.tabBarController?.tabBar.isHidden = true

        // 完全全屏显示，去除所有安全区域
        // if #available(iOS 11.0, *) {
            self.webview.scrollView.contentInsetAdjustmentBehavior = .never
        // }
//        self.automaticallyAdjustsScrollViewInsets = false
//        self.contentInsetAdjustmentBehavior = .always
        self.edgesForExtendedLayout = .all
        self.extendedLayoutIncludesOpaqueBars = true

        // 检测是否有更新
        self.checkLoad()

        self.view.addSubview(self.webview)

        // 设置 webview 的约束，确保完全填充父视图
        self.webview.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            self.webview.topAnchor.constraint(equalTo: self.view.topAnchor),
            self.webview.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            self.webview.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            self.webview.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
        ])

        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHidden), name: UIResponder.keyboardWillHideNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.statusBarTap), name: NSNotification.Name(rawValue: "Notification_StatusBarTapped"), object: nil)
    }
    var onLoaded: (() -> Void)?
    func loaded() {
//        let fileManager = FileManager.default
//        let filePath:String = self.updateDirectory + "\(String(self.appId).toMd5)"
//        let exist = fileManager.fileExists(atPath: filePath)
//        if exist {
//            self.loadLocal(directory: filePath, appId: self.appId)
//        }
        if let loaded = self.onLoaded {
            loaded()
        }
    }
    @objc func statusBarTap() {
        self.sendToWebEvent(event: WebEventName.status_tap.rawValue, data: nil)
    }
    @objc func keyboardWillHidden(notification: Notification) {
        if let userInfo = notification.userInfo,
            let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double,
            let curve = userInfo[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt {
            let data: [String: Any] = ["duration": duration, "curve": curve]
            self.sendToWebEvent(event: WebEventName.keyboard_will_hide.rawValue, data: data)
        }
    }
    
    @objc func keyboardWillShow(notification: Notification) {
        if let userInfo = notification.userInfo,
            let value = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue,
            let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double,
            let curve = userInfo[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt {
            let keyboardFrame = value.cgRectValue
            let data: [String: Any] = ["rect":
                ["top": keyboardFrame.origin.y,
                 "left": keyboardFrame.origin.x,
                 "width": keyboardFrame.size.width,
                 "height": keyboardFrame.size.height],
                                       "duration": duration,
                                       "curve": curve]
            self.sendToWebEvent(event: WebEventName.keyboard_will_show.rawValue, data: data)
        }
    }
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if self.isKeyboardFollow == false {
            self.webview.scrollView.contentOffset = CGPoint(x: 0, y: 0)
        }
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        // 使用 Auto Layout 约束，不需要手动设置 frame
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
//        if self.appId > 0 {
            self.navigationController?.setNavigationBarHidden(false, animated: animated)
//        }
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
//        if self.tempModel?.showNavbar == false || self.appId > 0 {
            self.navigationController?.setNavigationBarHidden(true, animated: animated)
//        }
//        self.enterForeground()
    }
    deinit {
        do {
            if self.tempDirectory != "" {
                try FileManager.default.removeItem(atPath: self.tempDirectory)
            }
        } catch {
            debugPrint("remove file error")
        }
        self.musicTools?.removeCache()
        WebRespType.needRegistTypeValue.forEach {
            webview.configuration.userContentController.removeScriptMessageHandler(forName: $0)
        }
        NotificationCenter.default.removeObserver(self)
    }
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
//        self.callback?(self.tempModel?.backData)
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return self.statusBarStyle
    }

}


// MARK: - WKDelegate
extension WebViewController: WKUIDelegate, WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        debugPrint("web finish")
        self.hasLoadFinish = true
        if (self.isCache) {
            ControllerManager.shared.addControllerToCache(controller: self)
        }
    }
    func stringToDict(str: String) -> [String: Any]? {
        let data = str.data(using:String.Encoding.utf8)
        if let dict = try? JSONSerialization.jsonObject(with: data!, options: .mutableContainers)as? [String:Any] {
            return dict
        }
        return nil
    }
    func dictToString(dic: [String:Any]) ->String? {
        let data = try? JSONSerialization.data(withJSONObject: dic,options: [])
        let str = String(data: data!,encoding:String.Encoding.utf8)
        return str
    }
    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
        
        if let payload = stringToDict(str: prompt),
           let name = payload["name"] as? String,
           let promptType = WebPromptType(rawValue: name) {
            completionHandler(fromJS(type: promptType, body: payload["args"] as Any))
        } else {
            completionHandler(nil)
        }
    
    }
    
    func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        decisionHandler(.allow)
    }
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        let scheme = navigationAction.request.url?.scheme?.lowercased()
        if scheme == "pinduoduo" {
//            print("---start--%@", scheme ?? "")
            if let url = navigationAction.request.url {
                if UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url)
                }
            }
            decisionHandler(.cancel)
        } else {
            decisionHandler(.allow)
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        debugPrint("web error1 %@", error)
    }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        debugPrint("web error2 %@", error)
    }
}
extension WebViewController {
    func scrollViewShouldScrollToTop(_ scrollView: UIScrollView) -> Bool {
        
        return false
    }
}

