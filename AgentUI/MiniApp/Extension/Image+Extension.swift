//
//  Image+Extension.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/9/4.
//

import Foundation
import UIKit

extension UIImage {
    func toBase64() -> String {
        //将获取的图片通过jpegData(compressionQuality: 1.0)方法转成Data类型的数据。
        //参数1.0表示不压缩，因为jpeg是有损格式，jpg和jpeg都用这个方法。无损格式PNG使用pngData()方法转换，没有参数，也就是不压缩。
        let imageData: Data? = self.jpegData(compressionQuality: 1.0)
        let str: String = imageData!.base64EncodedString(options: Data.Base64EncodingOptions.lineLength64Characters)
        //返回
        return str
    }
    func compressionImage(_ maxSizeKB: CGFloat = 250, size: CGSize? = nil) -> UIImage? {
        let data = self.compressionImageData(maxSizeKB, size: size)
        return UIImage(data: data)
    }
    ///图片尺寸以及大小压缩
    func compressionImageData(_ maxSizeKB: CGFloat = 250, size: CGSize? = nil) -> Data {
        ///先调整图片尺寸
        guard let newImage = self.resizeImageSize(with: size) else { return Data() }
        //再调整大小
        var resizeRate: CGFloat = 0.8
        guard var originImageData = newImage.jpegData(compressionQuality: resizeRate) else { return Data() }
        //UIImageJPEGRepresentation(newImage,CGFloat(resizeRate)) else { return nil }
        var sizeOriginKB: CGFloat = CGFloat((originImageData.count)) / 1024.0
        while sizeOriginKB > maxSizeKB && resizeRate > 0.1 {
            guard let imageData = newImage.jpegData(compressionQuality: resizeRate) else { return Data() }
            originImageData = imageData
            sizeOriginKB = CGFloat(imageData.count) / 1024.0
            resizeRate -= 0.15
        }
        return originImageData
    }
    //图片尺寸压缩
    func resizeImageSize(with size: CGSize?) -> UIImage? {
        let resizeSize = size ?? CGSize(width: 640, height: 1280)
        
        let width = self.size.width
        let height = self.size.height
        let scale = width/height
        var sizeChange = CGSize()
        
        if width <= resizeSize.width && height <= resizeSize.height { //a，图片宽高小于标准值图片尺寸保持不变，不改变图片大小
            return self
        } else if width > resizeSize.width || height > resizeSize.height {//b,宽或高大于标准值
            
            if scale <= 2 && scale >= 1 {
                let changedWidth: CGFloat = resizeSize.width
                let changedheight: CGFloat = changedWidth / scale
                sizeChange = CGSize(width: changedWidth, height: changedheight)
                
            } else if scale >= 0.5 && scale <= 1 {
                
                let changedheight: CGFloat = resizeSize.height
                let changedWidth: CGFloat = changedheight * scale
                sizeChange = CGSize(width: changedWidth, height: changedheight)
                
            } else if width > 640 && height > resizeSize.height {//宽以及高均大于标准值，但是图片宽高比大于2时，
                
                if scale > 2 {//高的值比较小
                    
                    let changedheight: CGFloat = resizeSize.height
                    let changedWidth: CGFloat = changedheight * scale
                    sizeChange = CGSize(width: changedWidth, height: changedheight)
                    
                } else if scale < 0.5 {//宽的值比较小
                    
                    let changedWidth: CGFloat = resizeSize.width
                    let changedheight: CGFloat = changedWidth / scale
                    sizeChange = CGSize(width: changedWidth, height: changedheight)
                    
                }
            } else {//d, 宽或者高，只有一个大于1280，并且宽高比超过2，不改变图片大小
                return self
            }
        }
        debugPrint(sizeChange)
        ///新的尺寸生成图片
        UIGraphicsBeginImageContext(sizeChange)
        self.draw(in: CGRect.init(x: 0, y: 0, width: sizeChange.width, height: sizeChange.height))
        guard let resizedImg = UIGraphicsGetImageFromCurrentImageContext() else { return nil }
        UIGraphicsEndImageContext()
        
        return resizedImg
    }

}
