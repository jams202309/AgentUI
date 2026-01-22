//
//  KeyboardToolbarView.swift
//  FileEditor
//
//  Created on 09/01/2026.
//

import UIKit
internal import WebKit

// MARK: - KeyboardToolbarView
class KeyboardToolbarView: UIView {

    weak var delegate: KeyboardToolbarDelegate?

    private var toolbarItems: [ToolbarItem]
    private var isDebug: Bool
    private var currentToolbar: UIStackView!
    private var toolbarStack: [UIStackView] = []  // 工具栏栈
    private var scrollView: UIScrollView!

    init(items: [ToolbarItem], isDebug: Bool) {
        self.toolbarItems = items
        self.isDebug = isDebug
        super.init(frame: .zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// 更新工具栏配置
    func updateItems(_ newItems: [ToolbarItem]) {
        self.toolbarItems = newItems

        // 移除当前工具栏
        currentToolbar.removeFromSuperview()

        // 清空工具栏栈
        toolbarStack.removeAll()

        // 创建新的主工具栏
        currentToolbar = createToolbar(with: toolbarItems)
        scrollView.addSubview(currentToolbar)

        currentToolbar.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            currentToolbar.topAnchor.constraint(equalTo: scrollView.topAnchor),
            currentToolbar.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 12),
            currentToolbar.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -12),
            currentToolbar.heightAnchor.constraint(equalToConstant: 40)
        ])

        // 添加到栈
        toolbarStack.append(currentToolbar)
    }

    private func setupUI() {
        // 使用白色背景
        backgroundColor = .white

        // 添加顶部分隔线
        let separator = UIView()
        separator.backgroundColor = UIColor(white: 0.85, alpha: 1.0)
        addSubview(separator)
        separator.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            separator.topAnchor.constraint(equalTo: topAnchor),
            separator.leadingAnchor.constraint(equalTo: leadingAnchor),
            separator.trailingAnchor.constraint(equalTo: trailingAnchor),
            separator.heightAnchor.constraint(equalToConstant: 0.5)
        ])

        // 创建滚动视图
        scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.bounces = false
        addSubview(scrollView)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor),
            scrollView.heightAnchor.constraint(equalToConstant: 40)
        ])

        // 创建主工具栏
        currentToolbar = createToolbar(with: toolbarItems)
        scrollView.addSubview(currentToolbar)

        currentToolbar.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            currentToolbar.topAnchor.constraint(equalTo: scrollView.topAnchor),
            currentToolbar.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 12),
            currentToolbar.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -12),
            currentToolbar.heightAnchor.constraint(equalToConstant: 40)
        ])
    }

    private func createToolbar(with items: [ToolbarItem]) -> UIStackView {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fill
        stackView.spacing = 8
        stackView.alignment = .center

        for item in items {
            // 添加分隔线（如果需要）
            if item.line == true {
                let separator = createSeparator()
                stackView.addArrangedSubview(separator)
            }

            // 添加按钮
            let button = createButton(for: item)
            stackView.addArrangedSubview(button)
        }

        return stackView
    }

    private func createSeparator() -> UIView {
        let separator = UIView()
        separator.backgroundColor = UIColor(white: 0.75, alpha: 1.0)
        separator.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            separator.widthAnchor.constraint(equalToConstant: 0.5),
            separator.heightAnchor.constraint(equalToConstant: 24)
        ])
        return separator
    }

    private func createButton(for item: ToolbarItem) -> UIButton {
        let button = UIButton(type: .custom)
        button.accessibilityIdentifier = item.key

        // 设置图标显示属性
        button.imageView?.contentMode = .scaleAspectFit
        button.contentVerticalAlignment = .center
        button.contentHorizontalAlignment = .center
        button.imageEdgeInsets = UIEdgeInsets(top: 6, left: 6, bottom: 6, right: 6)

        // 加载图标（可能是异步的）
        if let iconPath = item.icon {
            loadImage(from: iconPath, for: button)
        } else {
            // 如果没有图标，显示文字
            button.setTitle(item.title ?? item.key, for: .normal)
            button.setTitleColor(.black, for: .normal)
            button.titleLabel?.font = UIFont.systemFont(ofSize: 10)
        }

        button.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)

        // 设置按钮大小
        button.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(equalToConstant: 32),
            button.heightAnchor.constraint(equalToConstant: 32)
        ])

        return button
    }

    /// 加载图标 - 支持网络图片、本地完整路径和相对路径
    private func loadImage(from path: String, for button: UIButton) {
        // 1. 网络图片：http:// 或 https://
        if path.hasPrefix("http://") || path.hasPrefix("https://") {
            // 先设置占位图标
            button.setImage(UIImage(systemName: "photo")?.withRenderingMode(.alwaysOriginal), for: .normal)

            // 异步加载网络图片
            loadNetworkImage(from: path) { [weak button] image in
                DispatchQueue.main.async {
                    button?.setImage(image?.withRenderingMode(.alwaysOriginal), for: .normal)
                }
            }
            return
        }

        // 2. 本地完整路径：file:// 或 / 开头的绝对路径
        if path.hasPrefix("file://") {
            // 移除 file:// 前缀
            let filePath = path.replacingOccurrences(of: "file://", with: "")
            if let image = UIImage(contentsOfFile: filePath) {
                button.setImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
                return
            }
        } else if path.hasPrefix("/") {
            // 直接使用绝对路径加载
            if let image = UIImage(contentsOfFile: path) {
                button.setImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
                return
            }
        }

        // 3. 相对路径：从 path 提取文件名
        let fileName = extractFileName(from: path)

        // 3.1 优先从 assets.bundle 加载图片
        if let bundlePath = Bundle.main.path(forResource: "assets", ofType: "bundle"),
           let bundle = Bundle(path: bundlePath),
           let image = UIImage(named: fileName, in: bundle, compatibleWith: nil) {
            button.setImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
            return
        }

        // 3.2 后备：使用系统图标（提取不带扩展名的名称）
        let iconName = extractIconName(from: fileName)
        if let systemImage = UIImage(systemName: getSystemIconName(for: iconName))?.withRenderingMode(.alwaysOriginal) {
            button.setImage(systemImage, for: .normal)
        }
    }

    /// 从路径中提取文件名（包含扩展名）
    private func extractFileName(from path: String) -> String {
        // 从 "/toolbars/undo.png" 提取 "undo.png"
        let components = path.components(separatedBy: "/")
        if let lastComponent = components.last {
            return lastComponent
        }
        return path
    }

    /// 从文件名中提取图标名称（不包含扩展名）
    private func extractIconName(from fileName: String) -> String {
        // 从 "undo.png" 提取 "undo"
        return fileName.replacingOccurrences(of: ".png", with: "")
            .replacingOccurrences(of: ".jpg", with: "")
            .replacingOccurrences(of: ".svg", with: "")
    }

    /// 网络图片内存缓存（内部访问，供 PickerCell 共享使用）
    internal static var imageCache = NSCache<NSString, UIImage>()

    /// 加载网络图片（异步加载 + 内存缓存）
    private func loadNetworkImage(from urlString: String, completion: @escaping (UIImage?) -> Void) {
        let cacheKey = urlString as NSString

        // 1. 检查内存缓存
        if let cachedImage = KeyboardToolbarView.imageCache.object(forKey: cacheKey) {
            completion(cachedImage)
            return
        }

        // 2. 异步下载图片
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data,
                  error == nil,
                  let image = UIImage(data: data) else {
                completion(nil)
                return
            }

            // 3. 缓存图片
            KeyboardToolbarView.imageCache.setObject(image, forKey: cacheKey)

            // 4. 返回图片
            completion(image)
        }.resume()
    }

    private func getSystemIconName(for iconName: String) -> String {
        switch iconName {
        case "undo": return "arrow.uturn.backward"
        case "redo": return "arrow.uturn.forward"
        case "plus": return "plus"
        case "a-large-small": return "textformat.size"
        case "image": return "photo"
        case "grid-3x3": return "square.grid.3x3"
        case "list-indent-decrease": return "decrease.indent"
        case "list-indent-increase": return "increase.indent"
        case "square-function": return "function"
        case "chevron-left": return "chevron.left"
        case "bold": return "bold"
        case "italic": return "italic"
        case "underline": return "underline"
        case "strikethrough": return "strikethrough"
        default: return "circle"
        }
    }

    @objc private func buttonTapped(_ sender: UIButton) {
        // 添加点击动画反馈
        UIView.animate(withDuration: 0.1, animations: {
            sender.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                sender.transform = .identity
            }
        }

        // 获取按钮的 key
        guard let key = sender.accessibilityIdentifier else { return }

        // 查找对应的 ToolbarItem
        if let item = findToolbarItem(by: key) {
            handleItemAction(item: item)
        }
    }

    /// 查找 ToolbarItem
    private func findToolbarItem(by key: String) -> ToolbarItem? {
        // 在当前工具栏配置中查找
        for item in toolbarItems {
            if item.key == key {
                return item
            }
            // 如果有子项，也要查找
            if let children = item.children {
                for childDict in children {
                    let childItem = ToolbarItem(from: childDict)
                    if childItem.key == key {
                        return childItem
                    }
                }
            }
        }
        return nil
    }

    /// 处理按钮动作
    private func handleItemAction(item: ToolbarItem) {
        // 特殊处理：返回按钮
        if item.key == "k-back" || item.key == "chevron-left" {
            switchBack()
            return
        }

        // 特殊处理：type = "toolbar" - 切换工具栏
        if item.type == .toolbar, let children = item.children {
            let childItems = children.map { ToolbarItem(from: $0) }
            switchToToolbar(items: childItems)
            return
        }

        // 特殊处理：type = "dropdown" - 显示下拉选择器
        if item.type == .dropdown, let children = item.children {
            showDropdownPicker(key: item.key, groups: children)
            return
        }

        // 特殊处理：type = "color" - 显示颜色选择器
        if item.type == .color, let children = item.children {
            showColorPicker(key: item.key, groups: children)
            return
        }

        // 普通按钮：通知代理
        delegate?.toolbarButtonTapped(key: item.key)
    }

    /// 显示颜色选择器（如果已打开则关闭）
    private func showColorPicker(key: String, groups: [[String: Any]]) {
        // 通知 WebViewController 切换颜色选择器状态
        NotificationCenter.default.post(
            name: NSNotification.Name("ToggleColorPicker"),
            object: nil,
            userInfo: ["key": key, "groups": groups]
        )
    }

    // MARK: - Toolbar Switching

    /// 切换到新工具栏
    private func switchToToolbar(items: [ToolbarItem]) {
        let newToolbar = createToolbar(with: items)
        scrollView.addSubview(newToolbar)

        newToolbar.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            newToolbar.topAnchor.constraint(equalTo: scrollView.topAnchor),
            newToolbar.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 12),
            newToolbar.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -12),
            newToolbar.heightAnchor.constraint(equalToConstant: 40)
        ])

        // 初始位置：在右侧
        newToolbar.transform = CGAffineTransform(translationX: bounds.width, y: 0)
        newToolbar.alpha = 0

        // 动画切换
        UIView.animate(withDuration: 0.3, animations: {
            self.currentToolbar.transform = CGAffineTransform(translationX: -self.bounds.width, y: 0)
            self.currentToolbar.alpha = 0
            newToolbar.transform = .identity
            newToolbar.alpha = 1
        }) { _ in
            self.currentToolbar.removeFromSuperview()
            self.currentToolbar = newToolbar
            self.toolbarStack.append(newToolbar)
        }
    }

    /// 返回到上一个工具栏
    private func switchBack() {
        guard toolbarStack.count > 1 else {
            // 如果栈中只有一个工具栏，恢复到主工具栏
            let mainToolbar = createToolbar(with: toolbarItems)
            switchToMainToolbar(mainToolbar)
            return
        }

        // 移除当前工具栏
        toolbarStack.removeLast()
        guard let previousToolbar = toolbarStack.last else { return }

        // 重新添加之前的工具栏
        scrollView.addSubview(previousToolbar)
        previousToolbar.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            previousToolbar.topAnchor.constraint(equalTo: scrollView.topAnchor),
            previousToolbar.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 12),
            previousToolbar.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -12),
            previousToolbar.heightAnchor.constraint(equalToConstant: 40)
        ])

        // 初始位置：在左侧
        previousToolbar.transform = CGAffineTransform(translationX: -bounds.width, y: 0)
        previousToolbar.alpha = 0

        // 动画切换
        UIView.animate(withDuration: 0.3, animations: {
            self.currentToolbar.transform = CGAffineTransform(translationX: self.bounds.width, y: 0)
            self.currentToolbar.alpha = 0
            previousToolbar.transform = .identity
            previousToolbar.alpha = 1
        }) { _ in
            self.currentToolbar.removeFromSuperview()
            self.currentToolbar = previousToolbar
        }
    }

    /// 切换到主工具栏
    private func switchToMainToolbar(_ mainToolbar: UIStackView) {
        scrollView.addSubview(mainToolbar)

        mainToolbar.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            mainToolbar.topAnchor.constraint(equalTo: scrollView.topAnchor),
            mainToolbar.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 12),
            mainToolbar.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -12),
            mainToolbar.heightAnchor.constraint(equalToConstant: 40)
        ])

        mainToolbar.transform = CGAffineTransform(translationX: -bounds.width, y: 0)
        mainToolbar.alpha = 0

        UIView.animate(withDuration: 0.3, animations: {
            self.currentToolbar.transform = CGAffineTransform(translationX: self.bounds.width, y: 0)
            self.currentToolbar.alpha = 0
            mainToolbar.transform = .identity
            mainToolbar.alpha = 1
        }) { _ in
            self.currentToolbar.removeFromSuperview()
            self.currentToolbar = mainToolbar
            self.toolbarStack = [mainToolbar]
        }
    }

    /// 显示下拉选择器（如果已打开则关闭）
    private func showDropdownPicker(key: String, groups: [[String: Any]]) {
        // 通知 WebViewController 切换底部选择器状态
        // 这里通过通知的方式传递数据
        NotificationCenter.default.post(
            name: NSNotification.Name("ToggleDropdownPicker"),
            object: nil,
            userInfo: ["key": key, "groups": groups]
        )
    }
}
