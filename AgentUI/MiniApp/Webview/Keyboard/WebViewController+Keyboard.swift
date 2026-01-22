//
//  WebViewController+Keyboard.swift
//  FileEditor
//
//  Created on 09/01/2026.
//

import UIKit
internal import WebKit
import ObjectiveC

// MARK: - WebViewController Keyboard Extension
extension WebViewController {

    // MARK: - Properties

    /// 键盘工具栏
    private var keyboardToolbar: KeyboardToolbarView? {
        get { return objc_getAssociatedObject(self, &KeyboardAssociatedKeys.keyboardToolbar) as? KeyboardToolbarView }
        set { objc_setAssociatedObject(self, &KeyboardAssociatedKeys.keyboardToolbar, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// 底部选择器视图
    private var bottomPickerView: BottomPickerProtocol? {
        get { return objc_getAssociatedObject(self, &KeyboardAssociatedKeys.bottomPickerView) as? BottomPickerProtocol }
        set { objc_setAssociatedObject(self, &KeyboardAssociatedKeys.bottomPickerView, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// 是否显示底部选择器
    private var isShowingBottomPicker: Bool {
        get { return (objc_getAssociatedObject(self, &KeyboardAssociatedKeys.isShowingBottomPicker) as? Bool) ?? false }
        set { objc_setAssociatedObject(self, &KeyboardAssociatedKeys.isShowingBottomPicker, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// 当前键盘高度
    private var currentKeyboardHeight: CGFloat {
        get { return (objc_getAssociatedObject(self, &KeyboardAssociatedKeys.currentKeyboardHeight) as? CGFloat) ?? 0 }
        set { objc_setAssociatedObject(self, &KeyboardAssociatedKeys.currentKeyboardHeight, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// 当前激活的选择器按钮的 key
    private var activePickerButtonKey: String? {
        get { return objc_getAssociatedObject(self, &KeyboardAssociatedKeys.activePickerButtonKey) as? String }
        set { objc_setAssociatedObject(self, &KeyboardAssociatedKeys.activePickerButtonKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// 固定白色背景视图
    private var keyboardBackgroundView: UIView? {
        get { return objc_getAssociatedObject(self, &KeyboardAssociatedKeys.keyboardBackgroundView) as? UIView }
        set { objc_setAssociatedObject(self, &KeyboardAssociatedKeys.keyboardBackgroundView, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    // MARK: - Public Methods

    /// 设置键盘工具栏
    func setupKeyboardToolbar() {
        // 解析 keyboardToolbars 配置
        if let toolbarItems = parseKeyboardToolbars() {
            // 创建固定白色背景
            setupKeyboardBackground()

            // 创建工具栏
            let toolbar = KeyboardToolbarView(items: toolbarItems, isDebug: self.isDebug)
            toolbar.delegate = self
            self.keyboardToolbar = toolbar

            // 添加键盘监听，手动管理工具栏显示
            setupKeyboardObservers()
        }
    }

    /// 设置固定白色背景
    private func setupKeyboardBackground() {
        // 如果已存在，不重复创建
        guard keyboardBackgroundView == nil else { return }

        let backgroundView = UIView()
        backgroundView.backgroundColor = .white
        self.keyboardBackgroundView = backgroundView

        view.addSubview(backgroundView)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundView.heightAnchor.constraint(equalToConstant: 0) // 初始高度为0
        ])
    }

    /// 更新键盘工具栏配置
    /// 当 keyboardToolbars 数据变化时调用此方法更新 UI
    func updateKeyboardToolbar() {
        // 解析新的配置
        if let toolbarItems = parseKeyboardToolbars() {
            // 如果工具栏已存在，更新配置
            if let existingToolbar = keyboardToolbar {
                existingToolbar.updateItems(toolbarItems)
            } else {
                // 如果工具栏不存在，创建新的
                setupKeyboardToolbar()
            }
        }
    }

    /// 解析 keyboardToolbars 配置
    private func parseKeyboardToolbars() -> [ToolbarItem]? {
        return self.keyboardToolbars?.map { ToolbarItem(from: $0) } ?? nil
    }

    /// 设置键盘监听
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardToolbarWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardToolbarWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )

        // 监听下拉选择器切换通知
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleToggleDropdownPicker(_:)),
            name: NSNotification.Name("ToggleDropdownPicker"),
            object: nil
        )

        // 监听颜色选择器切换通知
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleToggleColorPicker(_:)),
            name: NSNotification.Name("ToggleColorPicker"),
            object: nil
        )
    }

    /// 处理切换下拉选择器通知
    @objc private func handleToggleDropdownPicker(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let key = userInfo["key"] as? String,
              let groups = userInfo["groups"] as? [[String: Any]] else {
            return
        }

        // 如果已经打开
        if isShowingBottomPicker {
            // 检查当前是否是 BottomPickerView (下拉选择器)
            if let currentPicker = bottomPickerView as? BottomPickerView {
                // 相同类型: 直接更新内容，不关闭
                let dropdownGroups = groups.map { DropdownGroup(from: $0) }
                currentPicker.updateContent(with: dropdownGroups)

                // 更新高亮按钮
                updatePickerButtonHighlight(from: activePickerButtonKey, to: key)
            } else {
                // 不同类型 (当前是颜色选择器): 先关闭，再打开新的
                hideBottomPicker()
                // 延迟打开新的选择器，等待隐藏动画完成
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                    self?.showBottomPicker(with: groups)
                    self?.setPickerButtonHighlight(key: key, highlighted: true)
                }
            }
        } else {
            // 没有打开: 直接打开
            showBottomPicker(with: groups)
            setPickerButtonHighlight(key: key, highlighted: true)
        }
    }

    /// 处理切换颜色选择器通知
    @objc private func handleToggleColorPicker(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let key = userInfo["key"] as? String,
              let groups = userInfo["groups"] as? [[String: Any]] else {
            return
        }

        // 如果已经打开
        if isShowingBottomPicker {
            // 检查当前是否是 ColorPickerView (颜色选择器)
            if let currentPicker = bottomPickerView as? ColorPickerView {
                // 相同类型: 直接更新内容，不关闭
                let colorGroups = groups.map { ColorGroup(from: $0) }
                currentPicker.updateContent(with: colorGroups)

                // 更新高亮按钮
                updatePickerButtonHighlight(from: activePickerButtonKey, to: key)
            } else {
                // 不同类型 (当前是下拉选择器): 先关闭，再打开新的
                hideBottomPicker()
                // 延迟打开新的选择器，等待隐藏动画完成
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                    self?.showColorPicker(with: groups)
                    self?.setPickerButtonHighlight(key: key, highlighted: true)
                }
            }
        } else {
            // 没有打开: 直接打开
            showColorPicker(with: groups)
            setPickerButtonHighlight(key: key, highlighted: true)
        }
    }

    /// 存储的工具栏约束
    private var toolbarConstraints: [NSLayoutConstraint]? {
        get { return objc_getAssociatedObject(self, &KeyboardAssociatedKeys.toolbarConstraints) as? [NSLayoutConstraint] }
        set { objc_setAssociatedObject(self, &KeyboardAssociatedKeys.toolbarConstraints, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// 键盘即将显示 - 显示工具栏
    @objc private func keyboardToolbarWillShow(_ notification: Notification) {
        guard let toolbar = keyboardToolbar,
              let userInfo = notification.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double,
              let curve = userInfo[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt else {
            return
        }

        // 如果 dropdown 正在显示,关闭它
        if isShowingBottomPicker, let pickerView = bottomPickerView {
            pickerView.hide { [weak self] in
                pickerView.removeFromSuperview()
                self?.bottomPickerView = nil
                self?.isShowingBottomPicker = false
            }
        }

        // 保存当前键盘高度
        currentKeyboardHeight = keyboardFrame.height

        // 如果工具栏还未添加到视图，添加它
        let isFirstTime = toolbar.superview == nil
        if isFirstTime {
            view.addSubview(toolbar)
            toolbar.translatesAutoresizingMaskIntoConstraints = false

            // 设置固定约束（leading, trailing, height）
            NSLayoutConstraint.activate([
                toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                toolbar.heightAnchor.constraint(equalToConstant: 40)
            ])
        }

        // 移除旧的 bottom 约束
        if let oldConstraints = toolbarConstraints {
            NSLayoutConstraint.deactivate(oldConstraints)
        }

        // 创建新的 bottom 约束
        let bottomConstraint = toolbar.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -keyboardFrame.height)
        NSLayoutConstraint.activate([bottomConstraint])
        toolbarConstraints = [bottomConstraint]

        // 更新白色背景高度
        if let backgroundView = keyboardBackgroundView {
            // 移除旧的高度约束
            backgroundView.constraints.forEach { constraint in
                if constraint.firstAttribute == .height {
                    constraint.isActive = false
                }
            }
            // 设置新的高度：工具栏高度 + 键盘高度
            backgroundView.heightAnchor.constraint(equalToConstant: 40 + keyboardFrame.height).isActive = true
        }

        // 使用键盘的动画曲线
        let animationCurve = UIView.AnimationCurve(rawValue: Int(curve)) ?? .easeInOut
        let animator = UIViewPropertyAnimator(duration: duration, curve: animationCurve) {
            self.view.layoutIfNeeded()
        }

        animator.startAnimation()
    }

    /// 键盘即将隐藏 - 隐藏工具栏
    @objc private func keyboardToolbarWillHide(_ notification: Notification) {
        // 如果正在显示底部选择器,不隐藏工具栏
        if isShowingBottomPicker {
            return
        }

        guard let toolbar = keyboardToolbar,
              toolbar.superview != nil,  // 确保工具栏在视图层级中
              let userInfo = notification.userInfo,
              let duration = userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double,
              let curve = userInfo[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt else {
            return
        }

        // 移除旧的 bottom 约束
        if let oldConstraints = toolbarConstraints {
            NSLayoutConstraint.deactivate(oldConstraints)
        }

        // 创建新的 bottom 约束，将工具栏移动到屏幕底部（隐藏）
        let bottomConstraint = toolbar.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 0)
        NSLayoutConstraint.activate([bottomConstraint])
        toolbarConstraints = [bottomConstraint]

        // 更新白色背景高度为0
        if let backgroundView = keyboardBackgroundView {
            // 移除旧的高度约束
            backgroundView.constraints.forEach { constraint in
                if constraint.firstAttribute == .height {
                    constraint.isActive = false
                }
            }
            // 设置高度为0
            backgroundView.heightAnchor.constraint(equalToConstant: 0).isActive = true
        }

        // 使用键盘的动画曲线
        let animationCurve = UIView.AnimationCurve(rawValue: Int(curve)) ?? .easeInOut
        let animator = UIViewPropertyAnimator(duration: duration, curve: animationCurve) {
            self.view.layoutIfNeeded()
        }

        animator.addCompletion { _ in
            toolbar.removeFromSuperview()
            self.toolbarConstraints = nil
        }

        animator.startAnimation()
    }

    /// 移除键盘工具栏
    func removeKeyboardToolbar() {
        // 移除观察者
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)

        // 移除工具栏
        keyboardToolbar?.removeFromSuperview()
        keyboardToolbar = nil

        // 移除背景视图
        keyboardBackgroundView?.removeFromSuperview()
        keyboardBackgroundView = nil
    }

    /// 显示底部选择器
    func showBottomPicker(with groups: [[String: Any]]? = nil) {
        guard !isShowingBottomPicker else { return }

        // 解析分组数据
        let dropdownGroups = groups?.map { DropdownGroup(from: $0) } ?? []

        // 使用当前键盘高度,如果没有则使用默认值
        let keyboardHeight = currentKeyboardHeight > 0 ? currentKeyboardHeight : 260

        // 创建底部选择器
        let pickerView = BottomPickerView(groups: dropdownGroups, height: keyboardHeight, isDebug: self.isDebug)
        pickerView.delegate = self
        self.bottomPickerView = pickerView

        // 添加到视图
        view.addSubview(pickerView)
        pickerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            pickerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pickerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            pickerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            pickerView.heightAnchor.constraint(equalToConstant: keyboardHeight)
        ])

        // 标记正在显示选择器
        isShowingBottomPicker = true

        // 更新白色背景高度：工具栏高度 + dropdown高度
        if let backgroundView = keyboardBackgroundView {
            // 移除旧的高度约束
            backgroundView.constraints.forEach { constraint in
                if constraint.firstAttribute == .height {
                    constraint.isActive = false
                }
            }
            // 设置新的高度
            backgroundView.heightAnchor.constraint(equalToConstant: 40 + keyboardHeight).isActive = true
        }

        // 隐藏键盘（但保持工具栏显示）
        webview.resignFirstResponder()

        // 显示动画
        pickerView.show()
    }

    /// 隐藏底部选择器
    func hideBottomPicker() {
        guard isShowingBottomPicker, let pickerView = bottomPickerView else { return }

        pickerView.hide { [weak self] in
            pickerView.removeFromSuperview()
            self?.bottomPickerView = nil
            self?.isShowingBottomPicker = false

            // 清除按钮高亮
            if let key = self?.activePickerButtonKey {
                self?.setPickerButtonHighlight(key: key, highlighted: false)
            }

            // 重新显示键盘
            self?.webview.becomeFirstResponder()
        }
    }

    /// 显示颜色选择器
    func showColorPicker(with groups: [[String: Any]]? = nil) {
        guard !isShowingBottomPicker else { return }

        // 解析颜色分组数据
        let colorGroups = groups?.map { ColorGroup(from: $0) } ?? []

        // 使用当前键盘高度,如果没有则使用默认值
        let keyboardHeight = currentKeyboardHeight > 0 ? currentKeyboardHeight : 260

        // 创建颜色选择器
        let pickerView = ColorPickerView(groups: colorGroups, height: keyboardHeight)
        pickerView.delegate = self
        self.bottomPickerView = pickerView

        // 添加到视图
        view.addSubview(pickerView)
        pickerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            pickerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            pickerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            pickerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            pickerView.heightAnchor.constraint(equalToConstant: keyboardHeight)
        ])

        // 标记正在显示选择器
        isShowingBottomPicker = true

        // 更新白色背景高度：工具栏高度 + color picker高度
        if let backgroundView = keyboardBackgroundView {
            // 移除旧的高度约束
            backgroundView.constraints.forEach { constraint in
                if constraint.firstAttribute == .height {
                    constraint.isActive = false
                }
            }
            // 设置新的高度
            backgroundView.heightAnchor.constraint(equalToConstant: 40 + keyboardHeight).isActive = true
        }

        // 隐藏键盘（但保持工具栏显示）
        webview.resignFirstResponder()

        // 显示动画
        pickerView.show()
    }

    // MARK: - Button Highlight Management

    /// 设置按钮高亮状态
    private func setPickerButtonHighlight(key: String, highlighted: Bool) {
        guard let toolbar = keyboardToolbar else { return }

        // 遍历工具栏中的所有按钮
        findButton(in: toolbar, with: key) { button in
            UIView.animate(withDuration: 0.2) {
                if highlighted {
                    // 高亮：浅灰色背景
                    button.backgroundColor = UIColor.systemGray5
                    button.layer.cornerRadius = 6
                } else {
                    // 取消高亮：透明背景
                    button.backgroundColor = .clear
                }
            }
        }

        // 更新当前激活的按钮 key
        if highlighted {
            activePickerButtonKey = key
        } else {
            activePickerButtonKey = nil
        }
    }

    /// 更新按钮高亮（从一个按钮切换到另一个按钮）
    private func updatePickerButtonHighlight(from oldKey: String?, to newKey: String) {
        // 如果旧按钮和新按钮相同，不需要更新
        if oldKey == newKey { return }

        // 取消旧按钮的高亮
        if let oldKey = oldKey {
            setPickerButtonHighlight(key: oldKey, highlighted: false)
        }

        // 设置新按钮的高亮
        setPickerButtonHighlight(key: newKey, highlighted: true)
    }

    /// 在视图层级中查找指定 key 的按钮
    private func findButton(in view: UIView, with key: String, completion: (UIButton) -> Void) {
        // 如果当前视图是按钮且 key 匹配
        if let button = view as? UIButton,
           button.accessibilityIdentifier == key {
            completion(button)
            return
        }

        // 递归查找子视图
        for subview in view.subviews {
            findButton(in: subview, with: key, completion: completion)
        }
    }
}

// MARK: - KeyboardToolbarDelegate Implementation
extension WebViewController: KeyboardToolbarDelegate {

    func toolbarButtonTapped(key: String) {
        print("🔧 工具栏按钮点击: \(key)")

        // 发送事件到 WebView
        let data: [String: Any] = ["key": key]
        sendToWebEvent(event: "keyboard_toolbar_action", data: data)
    }
}

// MARK: - BottomPickerDelegate
extension WebViewController: BottomPickerDelegate {

    func bottomPickerDidSelectItem(key: String, value: String?) {
        print("📝 选择了: key:\(key), value:\(value ?? "")")
        // 发送选择事件到 WebView
        sendToWebEvent(event: "keyboard_toolbar_action", data: ["key": key, "value": value])

        // 隐藏选择器
        hideBottomPicker()
    }

    func bottomPickerDidCancel() {
        print("❌ 取消选择")
        hideBottomPicker()
    }
}
