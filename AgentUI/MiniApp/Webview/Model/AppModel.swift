//
//  AppModel.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/8/27.
//

import Foundation
import UIKit

enum AppID {
//    static let loadingAppId = Int64(38)
//    static let uploaderAppId = Int64(39)
//    static let docxEditorId = Int64(34)
    
    static let loadingAppId = Int64(2)
    static let uploaderAppId = Int64(3)
    static let uploaderAPIAppId = Int64(7)
    
    static let docxEditorId = Int64(1)
    static let excelEditorId = Int64(4)
    static let pptEditorId = Int64(5)
    static let pdfEditorId = Int64(6)
    
    static let tempAppId = 0
}



class AppResponse {
    var code: Int = 20000
    var data: Any?
    var msg: String = ""
    init(body: Any?) {
        guard (body != nil) else {return}
        if let payload = body as? [String:Any] {
            code = payload["code"] as? Int ?? 20000
            data = payload["data"]
            msg = payload["msg"] as? String ?? ""
        }
    }
}

@MainActor
struct AppUpdateResponse: Codable, Sendable {
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        code = try container.decode(Int.self, forKey: .code)
        data = try container.decodeIfPresent(AppUpdateData.self, forKey: .data)
        msg = try container.decode(String.self, forKey: .msg)
    }

    let code: Int
    let data: AppUpdateData?
    let msg: String

    enum CodingKeys: String, CodingKey {
        case code, data, msg
    }
}

@MainActor
struct AppUpdateData: Codable, Sendable {
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int64.self, forKey: .id)
        version = try container.decodeIfPresent(String.self, forKey: .version) ?? ""
        name = try container.decode(String.self, forKey: .name)
        brief = try container.decode(String.self, forKey: .brief)
        minVersion = try container.decodeIfPresent(String.self, forKey: .minVersion) ?? ""
        framework = try container.decode(Int.self, forKey: .framework)
        icon = try container.decode(String.self, forKey: .icon)
        if  container.contains(.updateMode) {
            updateMode = try container.decode(Int.self, forKey: .updateMode)
        } else {
            updateMode = 1
        }
        updateHost = try container.decodeIfPresent(String.self, forKey: .updateHost)
        
    }

    let id: Int64
    let version: String
    let name: String
    let brief: String
    let minVersion: String
    let framework: Int
    let icon: String
    let updateMode: Int
    let updateHost: String?

    enum CodingKeys: String, CodingKey {
        case id, version, name, brief, framework, icon
        case minVersion = "min_version"
        case updateMode = "update_mode"
        case updateHost = "update_host"
    }
}

class AppModel: NSObject {
    var appId: Int64
    var version: String
    var name: String
    var brief: String
    var minVersion: String
    var framework: Int
    var icon: String
    var updateMode: Int
    init(body: [String: Any]) {
        self.appId = body["id"] as? Int64 ?? 0
        self.version = body["version"] as? String ?? ""
        self.name = body["name"] as? String ?? ""
        self.brief = body["brief"] as? String ?? ""
        self.minVersion = body["min_version"] as? String ?? ""
        self.framework = body["framework"] as? Int ?? 100
        self.icon = body["icon"] as? String ?? ""
        self.updateMode = body["update_mode"] as? Int ?? 1
    }

    convenience init(updateData: AppUpdateData) {
        var body: [String: Any] = [
            "id": updateData.id,
            "version": updateData.version,
            "name": updateData.name,
            "brief": updateData.brief,
            "min_version": updateData.minVersion,
            "framework": updateData.framework,
            "icon": updateData.icon,
            "update_mode": updateData.updateMode
        ]
        if let host = updateData.updateHost {
            body["update_host"] = host
        }
        self.init(body: body)
    }
}

struct WebRespData {
    let handleId: String
    let data: [String: Any]
    
    init?(_ body: Any) {
        guard
            let resp = body as? [String: Any],
            let handleId = resp["handleId"] as? String,
            let data = resp["data"] as? [String: Any] else { return nil }
        self.handleId = handleId
        self.data = data
    }
}

struct TempModel {
    let url: String
    let showNavbar: Bool
    let title: String?
    let titleColor: UIColor
    let navbarBgColor: UIColor
    let statusBarStyle: UIStatusBarStyle
    let interfaceStyle: Int
    var backData: Any?
    init(_ body: Any) {
        let resp = body as? [String: Any]
        let url = resp?["url"] as? String ?? ""
        let showNavbar = resp?["showNavbar"] as? Bool ?? false
        self.url = url
        self.title = resp?["title"] as? String ?? ""
        self.showNavbar = showNavbar
        
        if let color = resp?["titleColor"] as? String {
            self.titleColor = UIColor(hex: color) ?? UIColor.black
        } else {
            self.titleColor = UIColor.black
        }
        if let color = resp?["navbarBgColor"] as? String {
            self.navbarBgColor = UIColor(hex: color) ?? UIColor.white
        } else {
            self.navbarBgColor = UIColor.white
        }
        if let barStyle = resp?["statusBarStyle"] as? Int {
            self.statusBarStyle = UIStatusBarStyle(rawValue: barStyle) ?? .default
        } else {
            self.statusBarStyle = .default
        }
        self.interfaceStyle = resp?["interfaceStyle"] as? Int ?? 1
    }
}

struct OpenAppModel {
    let schemeUrl: String
    init(_ body: Any) {
        let resp = body as? [String: Any]
        let url = resp?["url"] as? String ?? ""
        self.schemeUrl = url
    }
}
