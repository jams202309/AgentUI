//
//  WebViewControllerWrapper.swift
//  PGChat
//
//  Created by Ran Jun on 13/01/2026.
//


import UIKit
import SwiftUI

enum EditorType: Int {
    case docx = 1
    case excel = 2
    case ppt = 3
    case pdf = 4
}

struct EditorControllerWrapper: UIViewControllerRepresentable {
    let docId: String
    let type: EditorType
    @Environment(\.dismiss) private var dismiss


    func makeUIViewController(context: Context) -> WebViewController {
        let appId: Int64 = switch type {
        case .docx: AppID.docxEditorId
        case .excel: AppID.excelEditorId
        case .ppt: AppID.pptEditorId
        case .pdf: AppID.pdfEditorId
        }

        let controller = ControllerManager.shared.getEditorController(docId: docId, appId: appId)
//        let navController = UINavigationController(rootViewController: controller)
//        navController.modalPresentationStyle = .fullScreen
//        navController.isNavigationBarHidden = true
        controller.modalPresentationStyle = .fullScreen
        return controller
    }
    func updateUIViewController(_ uiViewController: WebViewController, context: Context) {
        // Update if needed
    }
//    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
//        // 不需要更新
//    }
//
//    func makeCoordinator() -> Coordinator {
//        Coordinator(dismiss: dismiss)
//    }
//
//    class Coordinator: NSObject {
//        let dismiss: DismissAction
//
//        init(dismiss: DismissAction) {
//            self.dismiss = dismiss
//        }
//
//        @objc func dismissController() {
//            dismiss()
//        }
//    }
}
