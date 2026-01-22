//
//  CGRect+Extension.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/10/15.
//

import Foundation

extension CGRect {
    var x: CGFloat {
        set(v) {
            self.origin.x = v
        }
        get {
            return self.origin.x
        }
    }
    var y: CGFloat {
        set(v) {
            self.origin.y = v
        }
        get {
            return self.origin.y
        }
    }
    
}
