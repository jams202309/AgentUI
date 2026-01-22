//
//  ImageCropManager.swift
//  AgentUI
//
//  Created by Claude on 2026/01/22.
//  Converted from Objective-C
//

import UIKit
import CoreGraphics

@objc public class ImageCropManager: NSObject {

    /// 获得裁剪后的图片
    @objc public static func cropImageView(_ imageView: UIImageView, to rect: CGRect, zoomScale: CGFloat, containerView: UIView) -> UIImage? {
        var transform = CGAffineTransform.identity

        // 平移的处理
        let imageViewRect = imageView.convert(imageView.bounds, to: containerView)
        let point = CGPoint(x: imageViewRect.origin.x + imageViewRect.size.width / 2,
                           y: imageViewRect.origin.y + imageViewRect.size.height / 2)
        let xMargin = containerView.frame.size.width - rect.maxX - rect.origin.x
        let zeroPoint = CGPoint(x: (containerView.frame.width - xMargin) / 2,
                               y: containerView.center.y)
        let translation = CGPoint(x: point.x - zeroPoint.x, y: point.y - zeroPoint.y)
        transform = transform.translatedBy(x: translation.x, y: translation.y)

        // 缩放的处理
        transform = transform.scaledBy(x: zoomScale, y: zoomScale)

        guard let sourceImage = imageView.image?.cgImage else { return nil }

        guard let imageRef = newTransformedImage(transform: transform,
                                                sourceImage: sourceImage,
                                                sourceSize: imageView.image!.size,
                                                outputWidth: rect.size.width * UIScreen.main.scale,
                                                cropSize: rect.size,
                                                imageViewSize: imageView.frame.size) else {
            return nil
        }

        let croppedImage = UIImage(cgImage: imageRef)
        return croppedImage
    }

    private static func newTransformedImage(transform: CGAffineTransform,
                                           sourceImage: CGImage,
                                           sourceSize: CGSize,
                                           outputWidth: CGFloat,
                                           cropSize: CGSize,
                                           imageViewSize: CGSize) -> CGImage? {
        guard let source = newScaledImage(source: sourceImage, toSize: sourceSize) else {
            return nil
        }

        let aspect = cropSize.height / cropSize.width
        let outputSize = CGSize(width: outputWidth, height: outputWidth * aspect)

        guard let colorSpace = source.colorSpace else { return nil }
        guard let context = CGContext(data: nil,
                                     width: Int(outputSize.width),
                                     height: Int(outputSize.height),
                                     bitsPerComponent: source.bitsPerComponent,
                                     bytesPerRow: 0,
                                     space: colorSpace,
                                     bitmapInfo: source.bitmapInfo.rawValue) else {
            return nil
        }

        context.setFillColor(UIColor.clear.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: outputSize.width, height: outputSize.height))

        var uiCoords = CGAffineTransform(scaleX: outputSize.width / cropSize.width,
                                        y: outputSize.height / cropSize.height)
        uiCoords = uiCoords.translatedBy(x: cropSize.width / 2.0, y: cropSize.height / 2.0)
        uiCoords = uiCoords.scaledBy(x: 1.0, y: -1.0)
        context.concatenate(uiCoords)

        context.concatenate(transform)
        context.scaleBy(x: 1.0, y: -1.0)

        context.draw(source,
                    in: CGRect(x: -imageViewSize.width / 2,
                              y: -imageViewSize.height / 2.0,
                              width: imageViewSize.width,
                              height: imageViewSize.height))

        let resultRef = context.makeImage()
        return resultRef
    }

    private static func newScaledImage(source: CGImage, toSize size: CGSize) -> CGImage? {
        let rgbColorSpace = CGColorSpaceCreateDeviceRGB()

        guard let context = CGContext(data: nil,
                                     width: Int(size.width),
                                     height: Int(size.height),
                                     bitsPerComponent: 8,
                                     bytesPerRow: 0,
                                     space: rgbColorSpace,
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue) else {
            return nil
        }

        context.interpolationQuality = .none
        context.translateBy(x: size.width / 2, y: size.height / 2)

        context.draw(source,
                    in: CGRect(x: -size.width / 2,
                              y: -size.height / 2,
                              width: size.width,
                              height: size.height))

        return context.makeImage()
    }

    /// 获取圆形图片
    @objc public static func circularClipImage(_ image: UIImage) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(image.size, false, UIScreen.main.scale)

        guard let ctx = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return nil
        }

        let rect = CGRect(x: 0, y: 0, width: image.size.width, height: image.size.height)
        ctx.addEllipse(in: rect)
        ctx.clip()

        image.draw(in: rect)
        let circleImage = UIGraphicsGetImageFromCurrentImageContext()

        UIGraphicsEndImageContext()
        return circleImage
    }
}
