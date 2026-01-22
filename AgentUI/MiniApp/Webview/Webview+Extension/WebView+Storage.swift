//
//  WebView+Storage.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/9/3.
//

import Foundation
import UIKit
extension WebViewController {
    func setItem(body: Any?) {
        if let p = body as? [String: Any] {
            guard let key = p["key"] as? String, let value = p["value"] else { return }
            if key == "__auth" {
                if let userStr = value as? String,
                   let _ = userStr.json {
                    //
                }
                UserDefaults.standard.set(["value":value], forKey:"sslt_-\(key)")
            } else {
                UserDefaults.standard.set(["value":value], forKey:"\(self.appId)-\(key)")
            }
            
        }
    }
    func getItem(body: Any?) -> String? {
        if let p = body as? [String: Any] {
            guard let key = p["key"] as? String else { return nil }
            var p: Any?
            if key == "__auth" {
                p = UserDefaults.standard.object(forKey: "sslt_-\(key)")
                if let dict = p as? [String: String],
                   let user = dict["value"]?.json {
                    //
                }
            } else {
                p = UserDefaults.standard.object(forKey: "\(self.appId)-\(key)")
            }
            if let s = p as? [String:Any] {
                return dictToString(dic:s)
            }
        }
        return nil
    }
    func removeItem(body: Any?) {
        if let p = body as? [String: Any] {
            guard let key = p["key"] as? String else { return }
            if key == "__auth" {
                UserDefaults.standard.removeObject(forKey: "sslt_-\(key)")
            } else {
                UserDefaults.standard.removeObject(forKey: "\(self.appId)-\(key)")
            }
            
        }
    }
}
