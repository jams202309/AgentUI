//
//  Webview+File.swift
//  PGChat
//
//  Created by Ran Jun on 20/01/2026.
//

import Foundation

extension WebViewController {
    
    func createDocument(fileURL: URL, sessionId: String?) {
        var fileBase64: String = ""
        var fileSize: Int64 = 0

        do {
            // 开始访问安全范围资源
            let accessing = fileURL.startAccessingSecurityScopedResource()
            defer {
                if accessing {
                    fileURL.stopAccessingSecurityScopedResource()
                }
            }

            // 读取文件数据
            let fileData = try Data(contentsOf: fileURL)
            fileBase64 = fileData.base64EncodedString()
            fileSize = Int64(fileData.count)
        } catch {
            print("Error reading file: \(error.localizedDescription)")
        }

        self.onLoaded = { [weak self] in
            // 包含文件信息和 base64 数据
            self?.sendToWebEvent(event: "create.document", data: [
                "file_url": fileURL.absoluteString,
                "file_name": fileURL.lastPathComponent,
                "file_path": fileURL.path,
                "file_base64": fileBase64,
                "file_size": fileSize,
                "session_id": sessionId ?? ""
            ])
        }
//        // 包含文件信息和 base64 数据
//        self.sendToWebEvent(event: "create.document", data: [
//            "file_url": fileURL.absoluteString,
//            "file_name": fileURL.lastPathComponent,
//            "file_path": fileURL.path,
//            "file_base64": fileBase64,
//            "file_size": fileSize,
//            "session_id": sessionId ?? ""
//        ])
    }
}
