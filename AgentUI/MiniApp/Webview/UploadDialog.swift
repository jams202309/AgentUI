//
//  UploadDialog.swift
//  FileEditor
//
//  Created by Claude on 2025/12/31.
//

import SwiftUI

struct UploadDialog: View {
    @Binding var isPresented: Bool
    let fileURL: URL
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 半透明黑色背景（点击不关闭）
                if isPresented {
                    Color.black.opacity(0.5)
                        .ignoresSafeArea()
                }

                // 弹窗内容 - 居中显示
                UploadWebViewWrapper(appId: AppID.uploaderAppId, fileURL: fileURL, isPresented: $isPresented)
                    .frame(width: geometry.size.width * 0.9,
                           height: geometry.size.width * 0.8)
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
                    .scaleEffect(scale)
                    .opacity(opacity)
            }
            .onAppear {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                    scale = 1.0
                    opacity = 1.0
                }
            }
        }
    }

    private func dismiss() {
        withAnimation(.spring(response: 0.3)) {
            scale = 0.8
            opacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            isPresented = false
        }
    }
}

// WebViewController 包装器
struct UploadWebViewWrapper: UIViewControllerRepresentable {
    let appId: Int64
    let fileURL: URL
    @Binding var isPresented: Bool

    func makeUIViewController(context: Context) -> WebViewController {
        // 读取文件并转换为 base64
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

        // 构建 options，包含文件信息和 base64 数据
        let options: [String: Any] = [
            "file_url": fileURL.absoluteString,
            "file_name": fileURL.lastPathComponent,
            "file_path": fileURL.path,
            "file_base64": fileBase64,
            "file_size": fileSize
        ]

        let controller = ControllerManager.shared.getController(appId: appId, _options: options)
        controller.view.backgroundColor = .white

        // 设置文件创建代理
        controller.fileCreateDelegate = context.coordinator

        return controller
    }

    func updateUIViewController(_ uiViewController: WebViewController, context: Context) {
        // Update if needed
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(isPresented: $isPresented)
    }

    // MARK: - Coordinator
    class Coordinator: NSObject, FileCreateDelegate {
       
        @Binding var isPresented: Bool

        init(isPresented: Binding<Bool>) {
            self._isPresented = isPresented
        }

        func createFileSuccess(body: Any?) {
            print("✅ 文件创建成功，关闭弹窗")
            if let responseData = body {
                print("响应数据: \(responseData)")
            }

            // 关闭弹窗
            DispatchQueue.main.async {
                withAnimation(.spring(response: 0.3)) {
                    self.isPresented = false
                }
            }
        }
        
        func createFileProgress(body: Any?) {
            
        }
        func createFileFail(body: Any?) {
            print("❌ 文件创建失败，关闭弹窗")

            // 关闭弹窗
            DispatchQueue.main.async {
                withAnimation(.spring(response: 0.3)) {
                    self.isPresented = false
                }
            }
        }
    }
}
