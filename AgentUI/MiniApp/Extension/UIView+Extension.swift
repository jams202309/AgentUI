//
//  UIView+Extension.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/9/6.
//

import Foundation
import UIKit


extension UIView {
    var width: CGFloat {
        set(v) {
            return self.frame.size.width = v
        }
        get {
            return self.frame.size.width
        }
    }
    var height: CGFloat {
        set(v) {
            return self.frame.size.height = v
        }
        get {
            return self.frame.size.height
        }
    }
    var size: CGSize {
        set(v) {
            return self.frame.size = v
        }
        get {
            return self.frame.size
        }
    }
    var origin: CGPoint {
        set(v) {
            return self.frame.origin = v
        }
        get {
            return self.frame.origin
        }
    }
    var centerY: CGFloat {
        set(v) {
            self.center = CGPoint(x: self.center.x, y: v)
        }
        get {
            return self.center.y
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
