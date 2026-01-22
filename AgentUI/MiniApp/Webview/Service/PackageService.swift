//
//  PackageService.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/8/29.
//

import Foundation
import Alamofire

enum API {
    struct URL {
//        static let pkg = "http://localhost:12011/json"
//        static let filePkgs = "http://localhost:12009/pkgs/af7ed9da"
        static let pkg = "https://pkg-server.pagepeek.ai/package-serve/json"
        static let filePkgs = "https://pkg-server.pagepeek.ai/uploads/pkgs/af7ed9da"
    }
    struct FileDirectory {
        static let icon = "9949d07f/"
        static let pkg = "af7ed9da/"
    }
    struct App {
        static let detail = "/app/detail"
    }
}

final class PackageService {
    
    class func play(appId:Int64, type: Int) {
            
     
    }
}
