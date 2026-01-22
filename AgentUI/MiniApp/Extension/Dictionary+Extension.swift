//
//  Dictionary+Extension.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/11/11.
//

import Foundation


extension Dictionary {
    var string: String {
        if JSONSerialization.isValidJSONObject(self) {
            if let data =  try? JSONSerialization.data(withJSONObject: self, options: []) {
                return String.init(data: data, encoding: .utf8) ?? ""
            }
        }
        
        return ""
    }
}
