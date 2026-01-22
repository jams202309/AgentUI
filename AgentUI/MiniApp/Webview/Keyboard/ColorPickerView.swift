//
//  ColorPickerView.swift
//  FileEditor
//
//  Created on 09/01/2026.
//

import UIKit

// MARK: - ColorPickerView
class ColorPickerView: UIView, BottomPickerProtocol {

    weak var delegate: BottomPickerDelegate?

    private var containerView: UIView!
    private var collectionView: UICollectionView!
    private var groups: [ColorGroup]
    private var pickerHeight: CGFloat

    init(groups: [ColorGroup], height: CGFloat) {
        self.groups = groups
        self.pickerHeight = height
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
        layout.minimumInteritemSpacing = 10  // 统一列间距 10pt
        layout.minimumLineSpacing = 10  // 统一行间距 10pt
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)  // 统一边距 16pt

        // 两列布局
        let screenWidth = UIScreen.main.bounds.width
        let horizontalPadding: CGFloat = 16  // 左右边距各 16pt
        let horizontalSpacing: CGFloat = 10  // 列间距 10pt
        let itemWidth = (screenWidth - horizontalPadding * 2 - horizontalSpacing) / 2
        layout.itemSize = CGSize(width: itemWidth, height: 40)  // 统一高度 40pt

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .white
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(ColorPickerCell.self, forCellWithReuseIdentifier: "ColorPickerCell")
        collectionView.register(ColorPickerHeader.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "ColorPickerHeader")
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
    func updateContent(with newGroups: [ColorGroup]) {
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
extension ColorPickerView: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return groups.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return groups[section].children.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ColorPickerCell", for: indexPath) as! ColorPickerCell
        let group = groups[indexPath.section]
        let item = group.children[indexPath.row]
        cell.configure(with: item, type: group.type)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionHeader {
            let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "ColorPickerHeader", for: indexPath) as! ColorPickerHeader
            header.configure(with: groups[indexPath.section].title)
            return header
        }
        return UICollectionReusableView()
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.bounds.width, height: 40)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let group = groups[indexPath.section]
        let item = group.children[indexPath.row]
        delegate?.bottomPickerDidSelectItem(key: "\(group.key)", value: "\(item.color)")
    }
}

// MARK: - UIGestureRecognizerDelegate
extension ColorPickerView: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // 只有点击背景时才触发
        return touch.view == self
    }
}

// MARK: - ColorPickerHeader
class ColorPickerHeader: UICollectionReusableView {
    private let titleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = UIColor(white: 0.95, alpha: 1.0)

        titleLabel.font = UIFont.boldSystemFont(ofSize: 14)
        titleLabel.textColor = .darkGray
        addSubview(titleLabel)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    func configure(with title: String) {
        titleLabel.text = title
    }
}

// MARK: - ColorPickerCell
class ColorPickerCell: UICollectionViewCell {

    private let containerView = UIView()
    private let colorIndicatorView = UIView()
    private let colorLabel = UILabel()
    private let titleLabel = UILabel()
    private var widthConstraint: NSLayoutConstraint!
    private var heightConstraint: NSLayoutConstraint!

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

        // 颜色指示器/字母T容器
        colorIndicatorView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(colorIndicatorView)

        // 颜色标签（字母T）
        colorLabel.font = UIFont.boldSystemFont(ofSize: 20)
        colorLabel.text = "T"
        colorLabel.textAlignment = .center
        colorIndicatorView.addSubview(colorLabel)

        colorLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            colorLabel.centerXAnchor.constraint(equalTo: colorIndicatorView.centerXAnchor),
            colorLabel.centerYAnchor.constraint(equalTo: colorIndicatorView.centerYAnchor)
        ])

        // 创建可变的尺寸约束
        widthConstraint = colorIndicatorView.widthAnchor.constraint(equalToConstant: 24)
        heightConstraint = colorIndicatorView.heightAnchor.constraint(equalToConstant: 24)

        NSLayoutConstraint.activate([
            colorIndicatorView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            colorIndicatorView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            widthConstraint,
            heightConstraint
        ])

        // 标题
        titleLabel.font = UIFont.systemFont(ofSize: 15)
        titleLabel.textColor = .darkText
        containerView.addSubview(titleLabel)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: colorIndicatorView.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16)
        ])
    }

    func configure(with item: ColorItem, type: String) {
        titleLabel.text = item.title

        // 设置激活状态样式
        if item.active {
            containerView.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
            containerView.layer.borderColor = UIColor.systemBlue.cgColor
            containerView.layer.borderWidth = 2
            titleLabel.textColor = .systemBlue
        } else {
            containerView.backgroundColor = .white
            containerView.layer.borderColor = UIColor.systemGray4.cgColor
            containerView.layer.borderWidth = 1
            titleLabel.textColor = .darkText
        }

        if type == "text-color" {
            // 文字颜色：显示字母T，T的颜色为color (24×24)
            widthConstraint.constant = 24
            heightConstraint.constant = 24
            colorLabel.isHidden = false
            colorIndicatorView.backgroundColor = .clear
            colorIndicatorView.layer.cornerRadius = 0
            colorIndicatorView.layer.borderWidth = 0
            colorLabel.textColor = UIColor(hexString: item.color) ?? .black
        } else if type == "background-color" {
            // 背景颜色：显示12x12的矩形
            widthConstraint.constant = 12
            heightConstraint.constant = 12
            colorLabel.isHidden = true
            colorIndicatorView.layer.cornerRadius = 2

            if item.color.isEmpty {
                // 默认背景：显示空矩形边框
                colorIndicatorView.backgroundColor = .white
                colorIndicatorView.layer.borderWidth = 1
                colorIndicatorView.layer.borderColor = UIColor.lightGray.cgColor
            } else {
                colorIndicatorView.backgroundColor = UIColor(hexString: item.color) ?? .white
                colorIndicatorView.layer.borderWidth = 0
            }
        }
    }
}
