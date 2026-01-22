//
//  KeyboardModels.swift
//  FileEditor
//
//  Created by Ran Jun on 09/01/2026.
//

import Foundation

// MARK: - ToolbarItem Model
struct ToolbarItem {
    let key: String
    let icon: String?
    let title: String?
    let type: ToolbarItemType?
    let line: Bool?
    let children: [[String: Any]]?

    enum ToolbarItemType: String {
        case toolbar
        case dropdown
        case color
    }

    init(from dict: [String: Any]) {
        self.key = dict["key"] as? String ?? ""
        self.icon = dict["icon"] as? String
        self.title = dict["title"] as? String
        self.line = dict["line"] as? Bool
        self.children = dict["children"] as? [[String: Any]]

        if let typeStr = dict["type"] as? String {
            self.type = ToolbarItemType(rawValue: typeStr)
        } else {
            self.type = nil
        }
    }
}

// MARK: - DropdownGroup Model
struct DropdownGroup {
    let key: String
    let title: String
    let type: String  // "dropdown" or "color"
    let children: [DropdownItem]

    init(from dict: [String: Any]) {
        self.key = dict["key"] as? String ?? ""
        self.title = dict["title"] as? String ?? ""
        self.type = dict["type"] as? String ?? "dropdown"  // 默认为 dropdown

        if let childrenArray = dict["children"] as? [[String: Any]] {
            self.children = childrenArray.map { DropdownItem(from: $0) }
        } else {
            self.children = []
        }
    }
}

// MARK: - DropdownItem Model
struct DropdownItem {
    let key: String
    let title: String
    let icon: String?
    let active: Bool

    init(from dict: [String: Any]) {
        self.key = dict["key"] as? String ?? ""
        self.title = dict["title"] as? String ?? ""
        self.icon = dict["icon"] as? String
        self.active = dict["active"] as? Bool ?? false
    }
}

// MARK: - ColorGroup Model
struct ColorGroup {
    let key: String
    let type: String  // "text-color" or "background-color"
    let title: String
    let children: [ColorItem]

    init(from dict: [String: Any]) {
        self.key = dict["key"] as? String ?? ""
        self.type = dict["type"] as? String ?? ""
        self.title = dict["title"] as? String ?? ""

        if let childrenArray = dict["children"] as? [[String: Any]] {
            self.children = childrenArray.map { ColorItem(from: $0) }
        } else {
            self.children = []
        }
    }
}

// MARK: - ColorItem Model
struct ColorItem {
    let color: String
    let title: String
    let active: Bool

    init(from dict: [String: Any]) {
        self.color = dict["color"] as? String ?? ""
        self.title = dict["title"] as? String ?? ""
        self.active = dict["active"] as? Bool ?? false
    }
}
