//
//  BottomPickerView.swift
//  FileEditor
//
//  Created on 09/01/2026.
//

import UIKit

// MARK: - BottomPickerView
class BottomPickerView: UIView, BottomPickerProtocol {

    weak var delegate: BottomPickerDelegate?

    private var containerView: UIView!
    private var collectionView: UICollectionView!
    private var groups: [DropdownGroup]
    private var pickerHeight: CGFloat
    private var isDebug: Bool

    init(groups: [DropdownGroup], height: CGFloat, isDebug: Bool = false) {
        self.groups = groups
        self.pickerHeight = height
        self.isDebug = isDebug
        super.init(frame: .zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = UIColor.white.withAlphaComponent(0.95)

        // 创建容器视图
        containerView = UIView()
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 16
        containerView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        addSubview(containerView)

        containerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            containerView.heightAnchor.constraint(equalToConstant: pickerHeight)
        ])

        // 创建 CollectionView 布局（两列）
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        // 注意: 间距和 item 尺寸将在 UICollectionViewDelegateFlowLayout 中动态设置

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .white
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(DropdownPickerCell.self, forCellWithReuseIdentifier: "DropdownPickerCell")
        collectionView.register(DropdownPickerHeader.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "DropdownPickerHeader")
        containerView.addSubview(collectionView)

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: containerView.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])

        // 点击背景关闭
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        tapGesture.delegate = self
        addGestureRecognizer(tapGesture)

        // 初始状态
        containerView.transform = CGAffineTransform(translationX: 0, y: pickerHeight)
        alpha = 0
    }

    func show() {
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut) {
            self.containerView.transform = .identity
            self.alpha = 1
        }
    }

    func hide(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseIn, animations: {
            self.containerView.transform = CGAffineTransform(translationX: 0, y: self.pickerHeight)
            self.alpha = 0
        }) { _ in
            completion?()
        }
    }

    /// 更新内容 (不隐藏/显示)
    func updateContent(with newGroups: [DropdownGroup]) {
        self.groups = newGroups

        // 使用淡入淡出动画过渡
        UIView.transition(with: collectionView,
                         duration: 0.25,
                         options: .transitionCrossDissolve,
                         animations: {
            self.collectionView.reloadData()
        })
    }

    @objc private func backgroundTapped() {
        delegate?.bottomPickerDidCancel()
    }
}

// MARK: - UICollectionView Delegate & DataSource
extension BottomPickerView: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return groups.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return groups[section].children.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DropdownPickerCell", for: indexPath) as! DropdownPickerCell
        let group = groups[indexPath.section]
        let item = group.children[indexPath.item]
        cell.configure(with: item, type: group.type, isDebug: isDebug)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionHeader {
            let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "DropdownPickerHeader", for: indexPath) as! DropdownPickerHeader
            header.configure(with: groups[indexPath.section].title)
            return header
        }
        return UICollectionReusableView()
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.bounds.width, height: 40)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = groups[indexPath.section].children[indexPath.item]
        delegate?.bottomPickerDidSelectItem(key: item.key, value: nil)
    }

    // MARK: - UICollectionViewDelegateFlowLayout

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let screenWidth = UIScreen.main.bounds.width

        // 统一布局参数
        let horizontalPadding: CGFloat = 16  // 左右边距各 16pt
        let horizontalSpacing: CGFloat = 10  // 列间距 10pt
        let itemWidth = (screenWidth - horizontalPadding * 2 - horizontalSpacing) / 2
        return CGSize(width: itemWidth, height: 40)  // 高度 40pt
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10  // 统一列间距 10pt
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10  // 统一行间距 10pt
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        // 统一上下左右边距各 16pt
        return UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
    }
}

// MARK: - UIGestureRecognizerDelegate
extension BottomPickerView: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // 只有点击背景时才触���
        return touch.view == self
    }
}

// MARK: - PickerCell
class PickerCell: UITableViewCell {

    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = .white

        // 图标
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = .darkGray
        contentView.addSubview(iconImageView)

        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24)
        ])

        // 标题
        titleLabel.font = UIFont.systemFont(ofSize: 15)
        titleLabel.textColor = .darkText
        contentView.addSubview(titleLabel)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])
    }

    func configure(with item: DropdownItem, isDebug: Bool = false) {
        titleLabel.text = item.title

        // 加载图标
        if let iconPath = item.icon {
            loadImage(from: iconPath, isDebug: isDebug)
        } else {
            iconImageView.image = UIImage(systemName: "square")
        }
    }

    /// 加载图标（支持网络图片、本地完整路径和相对路径）
    private func loadImage(from path: String, isDebug: Bool) {
        // 1. 网络图片：http:// 或 https://
        if path.hasPrefix("http://") || path.hasPrefix("https://") {
            // 先设置占位图标
            iconImageView.image = UIImage(systemName: "photo")?.withRenderingMode(.alwaysOriginal)

            // 异步加载网络图片
            loadNetworkImage(from: path) { [weak self] image in
                DispatchQueue.main.async {
                    self?.iconImageView.image = image?.withRenderingMode(.alwaysOriginal)
                }
            }
            return
        }

        // 2. 本地完整路径：file:// 或 / 开头的绝对路径
        if path.hasPrefix("file://") {
            // 移除 file:// 前缀
            let filePath = path.replacingOccurrences(of: "file://", with: "")
            if let image = UIImage(contentsOfFile: filePath) {
                iconImageView.image = image.withRenderingMode(.alwaysOriginal)
                return
            }
        } else if path.hasPrefix("/") {
            // 直接使用绝对路径加载
            if let image = UIImage(contentsOfFile: path) {
                iconImageView.image = image.withRenderingMode(.alwaysOriginal)
                return
            }
        }

        // 3. 相对路径：从 path 提取文件名
        let fileName = extractFileName(from: path)

        // 3.1 优先从 assets.bundle 加载图片
        if let bundlePath = Bundle.main.path(forResource: "assets", ofType: "bundle"),
           let bundle = Bundle(path: bundlePath),
           let image = UIImage(named: fileName, in: bundle, compatibleWith: nil) {
            iconImageView.image = image.withRenderingMode(.alwaysOriginal)
            return
        }

        // 3.2 后备：使用系统图标（提取不带扩展名的名称）
        let iconName = extractIconName(from: fileName)
        if let systemImage = UIImage(systemName: getSystemIconName(for: iconName))?.withRenderingMode(.alwaysOriginal) {
            iconImageView.image = systemImage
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

    /// 网络图片内存缓存（使用 KeyboardToolbarView 的共享缓存）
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
        case "link": return "link"
        case "list": return "list.bullet"
        case "align-left": return "text.alignleft"
        case "align-center": return "text.aligncenter"
        case "align-right": return "text.alignright"
        case "bold": return "bold"
        case "italic": return "italic"
        case "underline": return "underline"
        default: return "square"
        }
    }
}

// MARK: - DropdownPickerCell
class DropdownPickerCell: UICollectionViewCell {

    private let containerView = UIView()
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()

    // 可变约束
    private var iconLeadingConstraint: NSLayoutConstraint!
    private var iconSizeConstraints: [NSLayoutConstraint] = []
    private var titleLeadingConstraint: NSLayoutConstraint!
    private var titleTrailingConstraint: NSLayoutConstraint!

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        contentView.backgroundColor = .clear

        // 容器视图 - 添加圆角边框
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 8
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor.systemGray4.cgColor
        contentView.addSubview(containerView)

        containerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])

        // 图标
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = .darkGray
        containerView.addSubview(iconImageView)

        iconImageView.translatesAutoresizingMaskIntoConstraints = false

        // 创建可变约束
        iconLeadingConstraint = iconImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12)
        let iconWidthConstraint = iconImageView.widthAnchor.constraint(equalToConstant: 24)
        let iconHeightConstraint = iconImageView.heightAnchor.constraint(equalToConstant: 24)
        iconSizeConstraints = [iconWidthConstraint, iconHeightConstraint]

        NSLayoutConstraint.activate([
            iconLeadingConstraint,
            iconImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            iconWidthConstraint,
            iconHeightConstraint
        ])

        // 标题
        titleLabel.font = UIFont.systemFont(ofSize: 14)
        titleLabel.textColor = .darkText
        titleLabel.numberOfLines = 1
        containerView.addSubview(titleLabel)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        // 创建可变约束
        titleLeadingConstraint = titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 8)
        titleTrailingConstraint = titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12)

        NSLayoutConstraint.activate([
            titleLeadingConstraint,
            titleLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            titleTrailingConstraint
        ])
    }

    func configure(with item: DropdownItem, type: String = "dropdown", isDebug: Bool = false) {
        titleLabel.text = item.title

        // 统一布局参数（适应 40pt 高度）
        iconLeadingConstraint.constant = 12  // 图标左边距 12pt
        iconSizeConstraints[0].constant = 24  // 图标宽度 24pt
        iconSizeConstraints[1].constant = 24  // 图标高度 24pt
        titleLeadingConstraint.constant = 8   // 图标-标题间距 8pt
        titleTrailingConstraint.constant = -12 // 标题右边距 12pt
        titleLabel.font = UIFont.systemFont(ofSize: 14)  // 字体 14pt

        // 设置激活状态样式
        if item.active {
            containerView.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
            containerView.layer.borderColor = UIColor.systemBlue.cgColor
            containerView.layer.borderWidth = 2
            titleLabel.textColor = .systemBlue
            iconImageView.tintColor = .systemBlue
        } else {
            containerView.backgroundColor = .white
            containerView.layer.borderColor = UIColor.systemGray4.cgColor
            containerView.layer.borderWidth = 1
            titleLabel.textColor = .darkText
            iconImageView.tintColor = .darkGray
        }

        // 加载图标
        if let iconPath = item.icon {
            loadImage(from: iconPath, isDebug: isDebug)
        } else {
            iconImageView.image = UIImage(systemName: "square")
        }
    }

    /// 加载图标（支持网络图片、本地完整路径和相对路径）
    private func loadImage(from path: String, isDebug: Bool) {
        // 1. 网络图片：http:// 或 https://
        if path.hasPrefix("http://") || path.hasPrefix("https://") {
            // 先设置占位图标
            iconImageView.image = UIImage(systemName: "photo")?.withRenderingMode(.alwaysOriginal)

            // 异步加载网络图片
            loadNetworkImage(from: path) { [weak self] image in
                DispatchQueue.main.async {
                    self?.iconImageView.image = image?.withRenderingMode(.alwaysOriginal)
                }
            }
            return
        }

        // 2. 本地完整路径：file:// 或 / 开头的绝对路径
        if path.hasPrefix("file://") {
            // 移除 file:// 前缀
            let filePath = path.replacingOccurrences(of: "file://", with: "")
            if let image = UIImage(contentsOfFile: filePath) {
                iconImageView.image = image.withRenderingMode(.alwaysOriginal)
                return
            }
        } else if path.hasPrefix("/") {
            // 直接使用绝对路径加载
            if let image = UIImage(contentsOfFile: path) {
                iconImageView.image = image.withRenderingMode(.alwaysOriginal)
                return
            }
        }

        // 3. 相对路径：从 path 提取文件名
        let fileName = extractFileName(from: path)

        // 3.1 优先从 assets.bundle 加载图片
        if let bundlePath = Bundle.main.path(forResource: "assets", ofType: "bundle"),
           let bundle = Bundle(path: bundlePath),
           let image = UIImage(named: fileName, in: bundle, compatibleWith: nil) {
            iconImageView.image = image.withRenderingMode(.alwaysOriginal)
            return
        }

        // 3.2 后备：使用系统图标（提取不带扩展名的名称）
        let iconName = extractIconName(from: fileName)
        if let systemImage = UIImage(systemName: getSystemIconName(for: iconName))?.withRenderingMode(.alwaysOriginal) {
            iconImageView.image = systemImage
        }
    }

    /// 从路径中提取文件名（包含扩展名）
    private func extractFileName(from path: String) -> String {
        let components = path.components(separatedBy: "/")
        if let lastComponent = components.last {
            return lastComponent
        }
        return path
    }

    /// 从文件名中提取图标名称（不包含扩展名）
    private func extractIconName(from fileName: String) -> String {
        return fileName.replacingOccurrences(of: ".png", with: "")
            .replacingOccurrences(of: ".jpg", with: "")
            .replacingOccurrences(of: ".svg", with: "")
    }

    /// 网络图片内存缓存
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
        case "link": return "link"
        case "list": return "list.bullet"
        case "align-left": return "text.alignleft"
        case "align-center": return "text.aligncenter"
        case "align-right": return "text.alignright"
        case "bold": return "bold"
        case "italic": return "italic"
        case "underline": return "underline"
        default: return "square"
        }
    }
}

// MARK: - DropdownPickerHeader
class DropdownPickerHeader: UICollectionReusableView {

    private let titleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = .white

        titleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        titleLabel.textColor = .darkText
        addSubview(titleLabel)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12)
        ])
    }

    func configure(with title: String) {
        titleLabel.text = title
    }
}
