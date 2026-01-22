//
//  WebView+Image.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/10/14.
//

import Foundation
import Photos
import UIKit
enum CropperDataType: Int {
    case base64 = 1
    case tempPath = 2
}
struct ImageOptions {
    var handleId: String
    var maxWidth: Int
    var maxHeight: Int
    var maxKB: CGFloat
    var dataType: CropperDataType = CropperDataType.base64
    init(handleId: String, data: [String: Any]) {
        self.handleId = handleId
        self.maxWidth = data["maxWidth"] as? Int ?? 256
        self.maxHeight = data["maxHeight"] as? Int ?? 256
        self.maxKB = data["maxWidth"] as? CGFloat ?? 64.0
        self.dataType = CropperDataType(rawValue: data["dataType"] as? Int ?? 1) ?? CropperDataType.base64
    }
}

extension WebViewController {
    
    func photoAuthorizationStatus() {
        let status = PHPhotoLibrary.authorizationStatus()
        if status == .authorized {
            print("already authorized")
        } else {
            PHPhotoLibrary.requestAuthorization({(_ status: PHAuthorizationStatus) -> Void in
                switch status {
                case .authorized:
                    //用户允许当前应用访问相册
                    print("authorized")
                    break
                case .denied:
                    //用户拒绝当前应用访问相册,我们需要提醒用户打开访问开关
                    break
                case .notDetermined:
                    //用户还没有做出选择
                    break
                case .restricted:
                    //家长控制,不允许访问
                    break
                case .limited:
                    break
                @unknown default:
                    break
                }
            })
        }
    }
    func selectImage(body: WebRespData, sourceType: UIImagePickerController.SourceType) {
        self.tempImageCropper = ImageOptions(handleId: body.handleId, data: body.data)
        let isFullScreen = body.data["fullScreen"] as? Bool ?? false
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = self
        if isFullScreen == true {
            picker.modalPresentationStyle = .custom
        }
        
        self.present(picker, animated: true, completion: nil)
    }
    func openPhotos(body: WebRespData) {
        self.selectImage(body: body, sourceType: .photoLibrary)
    }
    func openCamera(body: WebRespData) {
        self.selectImage(body: body, sourceType: .camera)
    }
}

extension WebViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            picker.dismiss(animated: true) {
                let clipper = ImageCropperController(image: image)
                clipper.modalPresentationStyle = .custom
                clipper.delegate = self
                self.present(clipper, animated: true, completion: nil)
            }
        }
    }
}

extension WebViewController: ImageCropperDelegate {
    func didFinishCropperImage(image: UIImage) {

        if let temp = self.tempImageCropper {
            var resp = AppJSModel(handle: temp.handleId)
            if temp.dataType == CropperDataType.base64 {
                resp.data = "data:image/png;base64,"+image.compressionImageData(temp.maxKB, size: CGSize(width: temp.maxWidth, height: temp.maxHeight)).toBase64
            } else if temp.dataType == CropperDataType.tempPath {
                let tempPath = "\(self.tempDirectory)\(Date().milliStamp.toMd5).png"
                if let data = image.pngData() {
                    FileManager.default.createFile(atPath: tempPath, contents: data)
                    resp.data = tempPath
                }
            }
            self.send(with: resp)
        }
        self.tempImageCropper = nil
    }
    func didCancelCropper() {
        self.tempImageCropper = nil
    }
}
