//
//  WebView+Send.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/8/27.
//

import Foundation
internal import WebKit

struct AppJSModel {
    var handle: String?
    var event: String?
    var code: Int
    var msg: String
    var data: Any
    
    init(handle: String, code: Int = 200, msg: String = "", data: Any = "") {
        self.handle = handle
        self.code = code
        self.msg = msg
        self.data = data
    }
    init(event: String, code: Int = 200, msg: String = "", data: Any = "") {
        self.event = event
        self.code = code
        self.msg = msg
        self.data = data
    }
    
    func convertToJSONString() -> String {
        var dic = ["code": self.code, "msg": self.msg, "data": self.data]
        if (self.handle != nil) {
            dic["handle"] = self.handle
        }
        if (self.event != nil) {
            dic["event"] = self.event
        }
        if JSONSerialization.isValidJSONObject(dic) {
            let data =  try! JSONSerialization.data(withJSONObject: dic, options: [])
            return String.init(data: data, encoding: .utf8)!
        } else {
            return "error msg"
        }
    }
}

extension WebViewController {
    //自定义通知事件
    enum WebEventName: String {
        case enter_background   = "enter_background"
        case enter_foreground   = "enter_foreground"
        case keyboard_will_show = "keyboard_will_show"
        case keyboard_will_hide = "keyboard_will_hide"
        case status_tap         = "status_tap"
        case progress           = "progress"
        case ad_dismiss         = "ad_dismiss"
    }
    func sendToWebEvent(event: String, data: Any?) {
        var mode = AppJSModel(event: event)
        mode.data = data ?? ""
        self.send(with: mode)
    }
    
    func send(with model: AppJSModel) {
        let message = model.convertToJSONString()
//        print("send to web---\(message)")
        self.webview.evaluateJavaScript("window.__webkitNotification(\(message))", completionHandler: nil)
    }
}
