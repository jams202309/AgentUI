# JavaScriptHandler 使用文档

## 功能概述

`JavaScriptHandler.swift` 实现了基于 JavaScriptCore 的文件上传功能，允许：
1. Swift 调用 JavaScript 代码
2. JavaScript 通过 Native Bridge 上传文件到服务器
3. 返回 JSON 格式的上传结果

## 架构流程

```
Swift (Native)  →  JavaScriptCore  →  Alamofire  →  服务器
     ↓                    ↓              ↓           ↓
读取文件 → 注入到 JS 环境 → 网络上传 → 返回 JSON
     ↑                    ↑              ↑           ↑
接收回调 ← 解析 Promise ← 处理响应 ← 服务器响应
```

## 核心组件

### 1. **JavaScriptUploadHandler** (单例类)
- 管理 JSContext 生命周期
- 注入原生函数到 JavaScript 环境
- 执行文件上传逻辑

### 2. **uploadFile()** 全局函数
- 主入口函数，供外部调用
- 读取文件并转换为 base64
- 调用 JavaScript 上传函数
- 返回上传结果

### 3. **数据模型**
- `FileInfo`: 文件信息（数据、文件名、MIME 类型）
- `UploadConfig`: 上传配置（URL、请求头、额外参数）
- `UploadResult`: 上传结果（成功状态、状态码、响应数据）

## 使用方法

### 基础用法

```swift
import Foundation

// 示例 1: 简单上传
let fileURL = URL(fileURLWithPath: "/path/to/image.jpg")

uploadFile(
    fileURL: fileURL,
    uploadURL: "https://api.example.com/upload"
) { result in
    if result.success {
        print("✅ 上传成功")
        print("状态码: \(result.statusCode)")
        print("响应数据: \(result.data ?? "")")
    } else {
        print("❌ 上传失败: \(result.error ?? "未知错误")")
    }
}
```

### 高级用法

```swift
// 示例 2: 带自定义参数和请求头
uploadFile(
    fileURL: fileURL,
    uploadURL: "https://api.example.com/upload",
    fieldName: "avatar",                                    // 表单字段名
    extraParams: [
        "user_id": "12345",
        "category": "profile",
        "timestamp": "\(Date().timeIntervalSince1970)"
    ],
    headers: [
        "Authorization": "Bearer YOUR_ACCESS_TOKEN",
        "X-Custom-Header": "CustomValue"
    ]
) { result in
    // 处理结果
    if result.success {
        // 尝试解析 JSON 响应
        if let jsonData = result.data?.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
            print("解析后的 JSON: \(json)")
        }
    }
}
```

### 在 SwiftUI 中使用

```swift
import SwiftUI

struct FileUploadView: View {
    @State private var uploadStatus = "等待上传"
    @State private var isUploading = false

    var body: some View {
        VStack {
            Text(uploadStatus)

            Button("上传文件") {
                uploadImage()
            }
            .disabled(isUploading)
        }
    }

    func uploadImage() {
        isUploading = true
        uploadStatus = "正在上传..."

        let fileURL = Bundle.main.url(forResource: "sample", withExtension: "jpg")!

        uploadFile(
            fileURL: fileURL,
            uploadURL: "https://api.example.com/upload",
            headers: ["Authorization": "Bearer TOKEN"]
        ) { result in
            DispatchQueue.main.async {
                isUploading = false

                if result.success {
                    uploadStatus = "上传成功！"
                } else {
                    uploadStatus = "上传失败: \(result.error ?? "未知错误")"
                }
            }
        }
    }
}
```

### 直接使用 JavaScriptCore

```swift
// 获取 JSContext
let jsHandler = JavaScriptUploadHandler.shared
let jsContext = jsHandler.getContext()

// 执行自定义 JS 代码
let customJS = """
async function customUpload() {
    const base64 = 'iVBORw0KGgoAAAANSUhEUgAAAAUA...';
    const config = {
        url: 'https://api.example.com/upload',
        fieldName: 'file',
        method: 'POST',
        headers: {
            'Authorization': 'Bearer TOKEN'
        },
        extraParams: {
            'user_id': '123'
        }
    };

    try {
        const result = await uploadFile(base64, 'test.png', 'image/png', config);
        return result;
    } catch (error) {
        return { error: error.message };
    }
}

customUpload();
"""

let result = jsHandler.executeJS(customJS)
print("JS 执行结果: \(result?.toString() ?? "")")
```

## JavaScript API 文档

### `uploadFile(fileBase64, filename, mimeType, config)`

在 JavaScript 环境中调用的全局函数。

**参数:**
- `fileBase64` (string): 文件的 base64 编码字符串
- `filename` (string): 文件名
- `mimeType` (string): MIME 类型（如 "image/jpeg"）
- `config` (object): 配置对象
  - `url` (string): 上传服务器地址 **[必填]**
  - `fieldName` (string): 表单字段名，默认 "file"
  - `method` (string): HTTP 方法，默认 "POST"
  - `headers` (object): 自定义请求头
  - `extraParams` (object): 额外表单参数

**返回值:** Promise<UploadResult>

```javascript
// JavaScript 调用示例
const result = await uploadFile(
    'iVBORw0KGgoAAAANSUhEUgAAAAUA...', // base64
    'avatar.png',                          // 文件名
    'image/png',                           // MIME 类型
    {
        url: 'https://api.example.com/upload',
        fieldName: 'avatar',
        headers: {
            'Authorization': 'Bearer TOKEN'
        },
        extraParams: {
            'user_id': '123'
        }
    }
);

if (result.success) {
    console.log('上传成功:', result.parsedData);
} else {
    console.error('上传失败:', result.error);
}
```

## 服务器端接口示例

### Node.js (Express + Multer)

```javascript
const express = require('express');
const multer = require('multer');
const app = express();

const upload = multer({ dest: 'uploads/' });

app.post('/upload', upload.single('file'), (req, res) => {
    const file = req.file;
    const extraParams = req.body;

    res.json({
        success: true,
        file: {
            filename: file.originalname,
            size: file.size,
            path: file.path
        },
        params: extraParams
    });
});

app.listen(3000);
```

### Python (Flask)

```python
from flask import Flask, request, jsonify

app = Flask(__name__)

@app.route('/upload', methods=['POST'])
def upload_file():
    file = request.files.get('file')
    extra_params = request.form.to_dict()

    if file:
        file.save(f'uploads/{file.filename}')
        return jsonify({
            'success': True,
            'file': {
                'filename': file.filename,
                'size': len(file.read())
            },
            'params': extra_params
        })

    return jsonify({'success': False, 'error': 'No file uploaded'}), 400

if __name__ == '__main__':
    app.run(port=3000)
```

## 注意事项

### 1. **文件大小限制**
- Base64 编码会增加约 33% 的数据量
- 建议上传文件不超过 10MB
- 大文件建议使用分片上传

### 2. **线程安全**
- JSContext 操作在主线程执行
- 上传回调自动切换到主线程
- SwiftUI 更新 UI 无需手动调度

### 3. **内存管理**
- JSContext 使用单例模式
- 注意 `[weak self]` 避免循环引用
- 大文件上传完成后自动释放内存

### 4. **错误处理**
- 网络错误会通过 `result.error` 返回
- JS 异常会被捕获并打印
- 建议在生产环境中添加日志上报

### 5. **安全建议**
- 使用 HTTPS 上传敏感文件
- 在请求头中添加身份验证 Token
- 服务器端验证文件类型和大小
- 不要在客户端硬编码 API 密钥

## 支持的文件类型

当前支持的 MIME 类型：
- 图片: jpg, jpeg, png, gif, webp, svg
- 文档: pdf, txt, json, xml, doc, docx, xls, xlsx, ppt, pptx
- 压缩: zip, rar
- 视频: mp4, avi, mov
- 音频: mp3, wav

其他类型会使用默认值 `application/octet-stream`。

## 调试技巧

### 开启上传进度日志

上传进度会自动打印到控制台：

```
📤 Upload Progress: 25%
📤 Upload Progress: 50%
📤 Upload Progress: 75%
📤 Upload Progress: 100%
```

### 查看 JavaScript 异常

JS 异常会自动捕获并打印：

```
❌ JS Exception: ReferenceError: uploadFile is not defined
```

### 测试 JSContext

```swift
let handler = JavaScriptUploadHandler.shared
let testJS = "typeof uploadFile"
let result = handler.executeJS(testJS)
print("uploadFile 函数类型: \(result?.toString() ?? "undefined")")
// 输出: uploadFile 函数类型: function
```

## 常见问题

### Q1: 上传失败，返回 "Invalid base64 data"
**A:** 检查文件是否正确读取，确保 base64 字符串格式正确。

### Q2: 服务器返回 413 Payload Too Large
**A:** 文件过大，需要调整服务器配置或使用分片上传。

### Q3: 上传成功但 `result.data` 为空
**A:** 检查服务器是否正确返回响应体。

### Q4: JavaScript Promise 一直不返回
**A:** 检查网络连接，增加超时处理逻辑。

## 更新日志

### v1.0.0 (2026-01-19)
- ✅ 初始版本发布
- ✅ 支持 JavaScriptCore 文件上传
- ✅ 支持自定义请求头和额外参数
- ✅ 支持上传进度回调
- ✅ 自动 JSON 解析

## 联系方式

如有问题或建议，请联系开发团队。
