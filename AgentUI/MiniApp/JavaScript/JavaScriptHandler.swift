//
//  JavaScriptHandler.swift
//  PGChat
//
//  Created by Ran Jun on 20/01/2026.
//

import Foundation
import UIKit

// MARK: - 单个上传任务
private class UploadTask: FileCreateDelegate {
    private var controller: WebViewController?
    private let taskId: String
    private var progressCallback: ((_ percent: Int) -> Void)?
    private var successCallback: ((_ data: Any?) -> Void)?
    private var errorCallback: ((_ data: Any?) -> Void)?

    init(taskId: String,
         progress: ((_ percent: Int) -> Void)?,
         success: ((_ data: Any?) -> Void)?,
         error: ((_ data: Any?) -> Void)?) {
        self.taskId = taskId
        self.progressCallback = progress
        self.successCallback = success
        self.errorCallback = error
    }

    func createFileSuccess(body: Any?) {
        if let data = body as? [String: Any] {
            successCallback?(data)
        }
        cleanup()
    }

    func createFileProgress(body: Any?) {
        if let data = body as? [String: Any] {
            let percent = data["percent"] as? Int ?? 0
            progressCallback?(percent)
        }
    }

    func createFileFail(body: Any?) {
        print("createFileFail for task: \(taskId)")
        errorCallback?(body)
        cleanup()
    }

    func start(fileURL: URL, sessionId: String?) {
        let controller = WebViewController(appId: AppID.uploaderAPIAppId, cache: true)
        controller.fileCreateDelegate = self
        self.controller = controller

        // 手动触发视图加载流程,但不添加到视图层次结构
        controller.loadViewIfNeeded()

        // 确保 webview 初始化完成后再调用 createDocument
        DispatchQueue.main.async {
            controller.createDocument(fileURL: fileURL, sessionId: sessionId)
        }
    }

    private func cleanup() {
        // 从管理器中移除任务并释放 controller
        UploadFile.shared.removeTask(taskId: taskId)
        controller = nil
        progressCallback = nil
        successCallback = nil
        errorCallback = nil
    }
}

// MARK: - 上传文件管理器(支持多任务并发)
class UploadFile {
    static let shared = UploadFile()

    private var activeTasks: [String: UploadTask] = [:]
    private let taskQueue = DispatchQueue(label: "com.pgchat.uploadfile", attributes: .concurrent)

    private init() {}

    /// 上传文件(支持多个文件同时上传)
    /// - Parameters:
    ///   - fileURL: 文件 URL
    ///   - sessionId: 会话 ID
    ///   - progress: 进度回调
    ///   - success: 成功回调
    ///   - error: 失败回调
    /// - Returns: 任务 ID,可用于取消任务
    @discardableResult
    func upload(fileURL: URL,
                sessionId: String? = nil,
                progress: ((_ percent: Int) -> Void)? = nil,
                success: ((_ data: Any?) -> Void)? = nil,
                error: ((_ data: Any?) -> Void)? = nil) -> String {

        let taskId = UUID().uuidString

        let task = UploadTask(
            taskId: taskId,
            progress: progress,
            success: success,
            error: error
        )

        taskQueue.async(flags: .barrier) {
            self.activeTasks[taskId] = task
        }

        task.start(fileURL: fileURL, sessionId: sessionId)

        return taskId
    }

    /// 取消指定的上传任务
    /// - Parameter taskId: 任务 ID
    func cancelTask(taskId: String) {
        taskQueue.async(flags: .barrier) {
            self.activeTasks.removeValue(forKey: taskId)
        }
    }

    /// 取消所有上传任务
    func cancelAllTasks() {
        taskQueue.async(flags: .barrier) {
            self.activeTasks.removeAll()
        }
    }

    /// 获取当前活跃的任务数量
    var activeTaskCount: Int {
        var count = 0
        taskQueue.sync {
            count = activeTasks.count
        }
        return count
    }

    fileprivate func removeTask(taskId: String) {
        taskQueue.async(flags: .barrier) {
            self.activeTasks.removeValue(forKey: taskId)
        }
    }
}
