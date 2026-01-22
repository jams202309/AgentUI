//
//  ImageCropperController.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/10/14.
//

import Foundation
import UIKit
protocol ImageCropperDelegate {
    func didFinishCropperImage(image:UIImage)
    func didCancelCropper()
}
class ImageCropperController: UIViewController {
    // 代理
    var delegate:ImageCropperDelegate?
    lazy var scrollView: UIScrollView = {
        let temp = UIScrollView()
        temp.frame = CGRect(x: 0, y: 0, width: self.view.width, height: self.view.height)
        temp.bouncesZoom = true
        temp.maximumZoomScale = 2.5
        temp.minimumZoomScale = 1.0
        temp.isMultipleTouchEnabled = true
        temp.delegate = self
        temp.scrollsToTop = false
        temp.showsHorizontalScrollIndicator = false
        temp.showsVerticalScrollIndicator = false
        temp.autoresizingMask = [.flexibleWidth,.flexibleHeight]
        temp.delaysContentTouches = false
        temp.canCancelContentTouches = true
        temp.alwaysBounceVertical = false
        temp.contentInsetAdjustmentBehavior = .never
        return temp
    }()
    
    var imageView = UIImageView()
    var oriImage: UIImage
    var cropRect: CGRect!
    init(image: UIImage) {
        oriImage = image
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        self.scrollView.backgroundColor = .black
        let left = 20.0
        let cropWidth = self.view.width - left*2
        self.cropRect = CGRect(x: left, y: (self.view.height - cropWidth)*0.5, width: cropWidth, height: cropWidth)
        self.view.addSubview(self.scrollView)

        self.scrollView.addSubview(self.imageView)
        
        self.imageView.backgroundColor = UIColor(white: 1.0, alpha: 0.5)
        self.imageView.contentMode = .scaleAspectFill
        self.imageView.clipsToBounds = true

        self.imageView.image = self.oriImage
    
        
        self.resizeSubviews()
        self.drawTheRect()
        
        
        // 设置按钮
        
        let cancelBtn = UIButton(frame: CGRect(x: 10, y: self.view.height - 100, width: 100, height: 40))
        cancelBtn.setTitle("取消", for: .normal)
        cancelBtn.addTarget(self, action: #selector(cancelBtnIsClicked), for: .touchUpInside)
        view.addSubview(cancelBtn)
        
        let okBtn = UIButton(frame: CGRect(x: self.view.width - 110, y: self.view.height - 100, width: 100, height: 40))
        okBtn.contentMode = .right
        okBtn.setTitle("完成", for: .normal)
        okBtn.addTarget(self, action: #selector(okBtnIsClicked), for: .touchUpInside)
        view.addSubview(okBtn)
    }
    @objc fileprivate func cancelBtnIsClicked(){
        self.delegate?.didCancelCropper()
        dismiss(animated: true, completion: nil)
    }
    
    @objc fileprivate func okBtnIsClicked(){
        let image = self.clipImage() ?? UIImage()
        self.delegate?.didFinishCropperImage(image: image)
        dismiss(animated: true, completion: nil)
    }
    
    /// 绘制选择框
    fileprivate func drawTheRect(){
        // 获取上下文 size表示图片大小 false表示透明 0表示自动适配屏幕大小
        UIGraphicsBeginImageContextWithOptions(UIScreen.main.bounds.size, false, 0)
        
        let context = UIGraphicsGetCurrentContext()
        context?.setFillColor(UIColor.init(red: 0, green: 0, blue: 0, alpha: 0.5).cgColor)
        context?.fill(UIScreen.main.bounds)
        context?.addRect(CGRect(x: self.cropRect.x, y: self.cropRect.y, width: self.cropRect.width , height: self.cropRect.height))
        context?.setBlendMode(.clear)
        context?.fillPath()
        
        // 绘制框框
        context?.setBlendMode(.color)
        context?.setStrokeColor(UIColor.white.cgColor)
        context?.setLineWidth(1.0)
        context?.stroke(CGRect(x: self.cropRect.x, y: self.cropRect.y, width: self.cropRect.width , height: self.cropRect.height))
        context?.strokePath()
        
        let img = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        let selectarea = UIImageView(image: img)
        selectarea.frame.origin = CGPoint(x: 0, y: 0)
        
        view.addSubview(selectarea)
    }
    fileprivate func clipImage()->UIImage?{
        let image = ImageCropManager.cropImageView(self.imageView, to: self.cropRect, zoomScale: self.scrollView.zoomScale, containerView: self.view)
//        let imageView = UIImageView()
//        imageView.image = image
//        imageView.frame = CGRect(x: 50, y: 100, width: 200, height: 200)
//        self.view.addSubview(imageView)
        return image
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.resizeSubviews()
    }
    func resizeSubviews() {
        self.imageView.origin = .zero
        self.imageView.width = self.scrollView.width
        
        guard let image = self.imageView.image else { return }
        if image.size.height / image.size.width > self.view.height / self.scrollView.width {
            self.imageView.height = floor(image.size.height / (image.size.width / self.scrollView.width))
        } else {
            var height = image.size.height / image.size.width * self.scrollView.width
            if height < 1 || height.isNaN {
                height = self.view.height
            }
            height = floor(height)
            self.imageView.height = height
            self.imageView.centerY = self.view.height / 2
        }
        
        if self.imageView.height > self.view.height && self.imageView.height - self.view.height <= 1 {
            self.imageView.height = self.view.height
        }
        
        let contentSizeH = max(self.imageView.height, self.view.height)
        self.scrollView.contentSize = CGSize(width: self.scrollView.width, height: contentSizeH)
        self.scrollView.scrollRectToVisible(self.view.bounds, animated: false)
        self.scrollView.alwaysBounceVertical = self.imageView.height <= self.view.height ? false : true
        
    
        self.refreshScrollViewContentSize()
        
    }
    func refreshScrollViewContentSize() {
        // 1.7.2 如果允许裁剪,需要让图片的任意部分都能在裁剪框内，于是对_scrollView做了如下处理：
        // 1.让contentSize增大(裁剪框右下角的图片部分)
        let contentWidthAdd = self.scrollView.width - CGRectGetMaxX(self.cropRect);
        let contentHeightAdd = (min(self.imageView.height, self.view.height) - self.cropRect.size.height) / 2
        let newSizeW = self.scrollView.contentSize.width + contentWidthAdd
        let newSizeH = max(self.scrollView.contentSize.height, self.view.height) + contentHeightAdd
        self.scrollView.contentSize = CGSizeMake(newSizeW, newSizeH);
        self.scrollView.alwaysBounceVertical = true;
        // 2.让scrollView新增滑动区域（裁剪框左上角的图片部分）
        if contentHeightAdd > 0 {
            self.scrollView.contentInset = UIEdgeInsets(top: contentHeightAdd, left: self.cropRect.origin.x, bottom:0, right: 0);
        } else {
            self.scrollView.contentInset = .zero;
        }
    }
}

extension ImageCropperController: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return self.imageView
    }
    func scrollViewWillBeginZooming(_ scrollView: UIScrollView, with view: UIView?) {
//        scrollView.contentInset = .zero
    }
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        self.refreshImageContainerViewCenter()
    }
    func scrollViewDidEndZooming(_ scrollView: UIScrollView, with view: UIView?, atScale scale: CGFloat) {
        self.refreshScrollViewContentSize()
    }
    func refreshImageContainerViewCenter() {
        let offsetX = (self.scrollView.width > self.scrollView.contentSize.width) ? ((self.scrollView.width - self.scrollView.contentSize.width) * 0.5) : 0.0
        let offsetY = (self.scrollView.height > self.scrollView.contentSize.height) ? ((self.scrollView.height - self.scrollView.contentSize.height) * 0.5) : 0.0
        self.imageView.center = CGPointMake(self.scrollView.contentSize.width * 0.5 + offsetX, self.scrollView.contentSize.height * 0.5 + offsetY);
    }
}
