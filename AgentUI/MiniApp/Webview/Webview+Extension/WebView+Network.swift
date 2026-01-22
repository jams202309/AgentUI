//
//  WebView+Network.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/9/2.
//

import Foundation
import Alamofire
import SwiftyJSON
import UIKit

struct JSRequestModel {
    var headers: HTTPHeaders?
    var url: String = ""
    var parameters: Any?
    var sortKeys: [String]?
    var method: HTTPMethod = .get
    ///表单上传
    var isMultipartForm: Bool = false
    init(data: [String: Any]?) {
        if let headers = data?["headers"] as? [String: String] {
            self.headers = HTTPHeaders(headers)
        }
        self.url = data?["url"] as? String ?? ""
        let md = data?["method"] as? String
        self.method = HTTPMethod(rawValue: md ?? "GET")
        self.parameters = data?["data"]
        self.sortKeys = data?["sortKeys"] as? [String] ?? nil
        if self.headers != nil {
            self.isMultipartForm = self.headers?.contains(where: { (header: Alamofire.HTTPHeader) -> Bool in
                if header.name == "Content-Type" && header.value.contains("multipart/form-data") {
                    return true
                }
                return false
            }) ?? false
        }
    }
}

struct JSFile {
    var data: Data?
    var mimeType: String
    var filename: String
    init(_ params: [String:Any]) {
        self.mimeType = params["mimeType"] as? String ?? ""
        self.filename = params["filename"] as? String ?? ""
        if let data = params["data"] as? String {
            self.data = Data(base64Encoded: data, options: .ignoreUnknownCharacters)
        } else if let data = params["data"] as? Array<Int> {
            // Array转Data
            self.data = Data(bytes: data, count: MemoryLayout<Int>.size * data.count)
        }
    }
}

extension WebViewController {
    func requestFormData(requestModel: JSRequestModel, handle: String) {
        var resp = AppJSModel(handle: handle)
        AF.upload(multipartFormData: { formData in
            if let parameters = requestModel.parameters as? Parameters {
                // 如果存在sortKeys，按照sortKeys的顺序追加数据
                if let sortKeys = requestModel.sortKeys, !sortKeys.isEmpty {
                    for key in sortKeys {
                        if let value = parameters[key] {
                            if key == "file", let file = value as? [String:Any] {
                                let jsFile = JSFile(file)
                                if let data = jsFile.data {
                                    formData.append(data, withName: key, fileName: jsFile.filename, mimeType: jsFile.mimeType)
                                }
                            } else {
                                let valueStr = value as? String ?? ""
                                formData.append((valueStr.data(using: String.Encoding.utf8))!, withName: key)
                            }
                        }
                    }
                } else {
                    // 如果没有sortKeys，使用默认的遍历顺序
                    for row in parameters {
                        if row.key == "file", let file = row.value as? [String:Any] {
                            let jsFile = JSFile(file)
                            if let data = jsFile.data {
                                formData.append(data, withName: row.key, fileName: jsFile.filename, mimeType: jsFile.mimeType)
                            }
                        } else {
                            let value = row.value as? String ?? ""
                            formData.append((value.data(using: String.Encoding.utf8))!, withName: row.key)
                        }
                    }
                }
            } else {
                formData.append("".data(using: String.Encoding.utf8)!, withName: "")
            }
        }, to: requestModel.url, method: requestModel.method, headers: requestModel.headers)
        .uploadProgress { progress in
            // 发送上传进度事件
            self.sendToWebEvent(event: handle, data: ["progress": progress.fractionCompleted, "completed": progress.completedUnitCount, "total": progress.totalUnitCount, "handle": handle])
        }
        .responseString { response in
            switch response.result {
            case .success(let data):
                resp.data = ["status": response.response?.statusCode ?? 404, "data": data]
                break
            case .failure(let error):
                resp.data = ["status": response.response?.statusCode ?? 404, "data": error]
                break
            }
            self.send(with: resp)
        }
    }
    func requestData(requestModel: JSRequestModel, data: Data, handle: String) {
        var resp = AppJSModel(handle: handle)
        AF.upload(data, to: requestModel.url, method: requestModel.method, headers: requestModel.headers)
        .uploadProgress { progress in
            // 发送上传进度事件
            self.sendToWebEvent(event: handle, data: ["progress": progress.fractionCompleted, "completed": progress.completedUnitCount, "total": progress.totalUnitCount, "handle": handle])
        }
        .responseString { response in
            switch response.result {
            case .success(let data):
                resp.data = ["status": response.response?.statusCode ?? 404, data: data]
                break
            case .failure(let error):
                resp.data = ["status": response.response?.statusCode ?? 404, "data": error]
                break
            }
            self.send(with: resp)
        }
    }
    func request(body: WebRespData) {
//        print("requestModel---\(body.data)")
        let requestModel = JSRequestModel(data: body.data)
        var resp = AppJSModel(handle: body.handleId)
        if requestModel.isMultipartForm {   //表单上次
            self.requestFormData(requestModel: requestModel, handle: body.handleId)
        } else if let data = (requestModel.parameters as? String)?.data(using: String.Encoding.utf8) {
            self.requestData(requestModel: requestModel, data: data, handle: body.handleId)
        } else {
            let parameters = requestModel.parameters as? Parameters ?? [:]
            AF.request(requestModel.url, method: requestModel.method, parameters: parameters, headers: requestModel.headers)
                .responseString { response in
                    switch response.result {
                    case .success(let data):
                        resp.data = ["status": response.response?.statusCode ?? 404, "data": data]
                        break
                    case .failure(let error):
                        resp.data = ["status": response.response?.statusCode ?? 404, "error": error.failureReason ?? ""]
                        break
                    }
                    self.send(with: resp)
            }
        }
        
    }
}




