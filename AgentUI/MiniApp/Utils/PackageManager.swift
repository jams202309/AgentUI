//
//  PackageManager.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/11/11.
//

import Foundation
import UIKit
import Alamofire

class PackageManager {
    static func checkVersion(completion: @escaping (String?, String?) -> Void){
        AF.request("https://itunes.apple.com/lookup?bundleId=com.make.tn", method: .get)
            .responseJSON(completionHandler: { response in
                switch response.result {
                case .success(let data):
                    let result = ((data as? [String:Any])?["results"] as? [Any])?[0]
                    if let version = (result as? [String:Any])?["version"] as? String {
                        completion(PackageManager.localVersion(), version)
                    }
                    break
                case .failure(_):
                    completion(nil, nil)
                    break
                }
            })
    }
    static func localVersion() -> String? {
        return Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
    }
    static func toAppStore() {
        let urlString = "itms-apps://itunes.apple.com/app/id1405358986"
        if let url = URL(string: urlString) {
            //根据iOS系统版本，分别处理
            if #available(iOS 10, *) {
                UIApplication.shared.open(url, options: [:], completionHandler: {(success) in
                    
                })
            } else {
                UIApplication.shared.openURL(url)
            }
        }
    }
}
