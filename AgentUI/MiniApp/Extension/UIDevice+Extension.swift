//
//  UIDevice+Extension.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/11/11.
//

import Foundation
import UIKit

//设备型号，只可得到是何设备，无法得到是第几代设备
//UIDevice.current.model
//系统版本型号,如iPhone OS
//UIDevice.current.systemVersion
//系统版本名称，如6.1.3
//UIDevice.current.systemName

extension UIDevice {
    static var platform: String {
        let iosLow = current.userInterfaceIdiom == .pad ? "ipad" :
        current.userInterfaceIdiom == .phone ? "ios" :
        current.userInterfaceIdiom == .tv ? "tv" :
        current.userInterfaceIdiom == .carPlay ? "carPlay": "mac"
  
        if #available(iOS 14.0, *) {
            return current.userInterfaceIdiom == .mac ? "mac" : iosLow
        } else {
            return iosLow
        }
    }
}
