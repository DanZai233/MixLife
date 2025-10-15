//
//  CustomButton.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import UIKit

// MARK: - Button Styles
enum ButtonStyle {
    case primary
    case secondary
    case outline
    case text
    case destructive
    case success
    case warning
}

enum ButtonSize {
    case small
    case medium
    case large
    
    var height: CGFloat {
        switch self {
        case .small: return 32
        case .medium: return 44
        case .large: return 56
        }
    }
    
    var font: UIFont {
        switch self {
        case .small: return .smallButtonTitle
        case .medium: return .buttonTitle
        case .large: return .bold(size: 18)
        }
    }
    
    var cornerRadius: CGFloat {
        return height / 2
    }
}

// MARK: - Custom Button
class CustomButton: UIButton {
    
    // MARK: - Properties
    
    var buttonStyle: ButtonStyle = .primary {
        didSet {
            updateAppearance()
        }
    }
    
    var buttonSize: ButtonSize = .medium {
        didSet {
            updateAppearance()
            updateConstraints()
        }
    }
    
    var isLoading: Bool = false {
        didSet {
            updateLoadingState()
        }
    }
    
    private var originalTitle: String?
    private var loadingIndicator: UIActivityIndicatorView?
    private var gradientLayer: CAGradientLayer?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupButton()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupButton()
    }
    
    convenience init(title: String, style: ButtonStyle = .primary, size: ButtonSize = .medium) {
        self.init(frame: .zero)
        setTitle(title, for: .normal)
        self.buttonStyle = style
        self.buttonSize = size
        updateAppearance()
    }
    
    // MARK: - Setup
    
    private func setupButton() {
        translatesAutoresizingMaskIntoConstraints = false
        
        // 设置基本属性
        titleLabel?.font = buttonSize.font
        layer.cornerRadius = buttonSize.cornerRadius
        
        // 添加触摸效果
        addTarget(self, action: #selector(touchDown), for: .touchDown)
        addTarget(self, action: #selector(touchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        
        updateAppearance()
        updateConstraints()
    }
    
    private func updateConstraints() {
        heightAnchor.constraint(equalToConstant: buttonSize.height).isActive = true
    }
    
    // MARK: - Appearance
    
    private func updateAppearance() {
        titleLabel?.font = buttonSize.font
        layer.cornerRadius = buttonSize.cornerRadius
        
        // 移除旧的渐变层
        gradientLayer?.removeFromSuperlayer()
        gradientLayer = nil
        
        switch buttonStyle {
        case .primary:
            setupPrimaryStyle()
        case .secondary:
            setupSecondaryStyle()
        case .outline:
            setupOutlineStyle()
        case .text:
            setupTextStyle()
        case .destructive:
            setupDestructiveStyle()
        case .success:
            setupSuccessStyle()
        case .warning:
            setupWarningStyle()
        }
        
        // 设置阴影
        if buttonStyle != .text {
            layer.shadowColor = UIColor.black.cgColor
            layer.shadowOffset = CGSize(width: 0, height: 2)
            layer.shadowRadius = 4
            layer.shadowOpacity = 0.1
        }
    }
    
    private func setupPrimaryStyle() {
        backgroundColor = .primaryColor
        setTitleColor(.white, for: .normal)
        setTitleColor(.white.withAlphaComponent(0.7), for: .highlighted)
        setTitleColor(.white.withAlphaComponent(0.5), for: .disabled)
        layer.borderWidth = 0
    }
    
    private func setupSecondaryStyle() {
        backgroundColor = .accentColor
        setTitleColor(.white, for: .normal)
        setTitleColor(.white.withAlphaComponent(0.7), for: .highlighted)
        setTitleColor(.white.withAlphaComponent(0.5), for: .disabled)
        layer.borderWidth = 0
    }
    
    private func setupOutlineStyle() {
        backgroundColor = .clear
        setTitleColor(.primaryColor, for: .normal)
        setTitleColor(.primaryColor.withAlphaComponent(0.7), for: .highlighted)
        setTitleColor(.primaryColor.withAlphaComponent(0.5), for: .disabled)
        layer.borderWidth = 2
        layer.borderColor = UIColor.primaryColor.cgColor
    }
    
    private func setupTextStyle() {
        backgroundColor = .clear
        setTitleColor(.primaryColor, for: .normal)
        setTitleColor(.primaryColor.withAlphaComponent(0.7), for: .highlighted)
        setTitleColor(.primaryColor.withAlphaComponent(0.5), for: .disabled)
        layer.borderWidth = 0
        layer.shadowOpacity = 0
    }
    
    private func setupDestructiveStyle() {
        backgroundColor = .errorColor
        setTitleColor(.white, for: .normal)
        setTitleColor(.white.withAlphaComponent(0.7), for: .highlighted)
        setTitleColor(.white.withAlphaComponent(0.5), for: .disabled)
        layer.borderWidth = 0
    }
    
    private func setupSuccessStyle() {
        backgroundColor = .successColor
        setTitleColor(.white, for: .normal)
        setTitleColor(.white.withAlphaComponent(0.7), for: .highlighted)
        setTitleColor(.white.withAlphaComponent(0.5), for: .disabled)
        layer.borderWidth = 0
    }
    
    private func setupWarningStyle() {
        backgroundColor = .warningColor
        setTitleColor(.white, for: .normal)
        setTitleColor(.white.withAlphaComponent(0.7), for: .highlighted)
        setTitleColor(.white.withAlphaComponent(0.5), for: .disabled)
        layer.borderWidth = 0
    }
    
    // MARK: - Loading State
    
    private func updateLoadingState() {
        if isLoading {
            startLoading()
        } else {
            stopLoading()
        }
    }
    
    private func startLoading() {
        isEnabled = false
        originalTitle = title(for: .normal)
        setTitle("", for: .normal)
        
        if loadingIndicator == nil {
            loadingIndicator = UIActivityIndicatorView(style: .medium)
            loadingIndicator?.color = titleColor(for: .normal)
            loadingIndicator?.translatesAutoresizingMaskIntoConstraints = false
            addSubview(loadingIndicator!)
            
            NSLayoutConstraint.activate([
                loadingIndicator!.centerXAnchor.constraint(equalTo: centerXAnchor),
                loadingIndicator!.centerYAnchor.constraint(equalTo: centerYAnchor)
            ])
        }
        
        loadingIndicator?.startAnimating()
    }
    
    private func stopLoading() {
        isEnabled = true
        setTitle(originalTitle, for: .normal)
        loadingIndicator?.stopAnimating()
        loadingIndicator?.removeFromSuperview()
        loadingIndicator = nil
    }
    
    // MARK: - Touch Effects
    
    @objc private func touchDown() {
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            self.alpha = 0.8
        }
        
        // 触觉反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
    
    @objc private func touchUp() {
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform.identity
            self.alpha = 1.0
        }
    }
    
    // MARK: - Gradient Support
    
    func setGradientBackground(colors: [UIColor]) {
        gradientLayer?.removeFromSuperlayer()
        
        let gradient = CAGradientLayer()
        gradient.colors = colors.map { $0.cgColor }
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.cornerRadius = layer.cornerRadius
        
        layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer?.frame = bounds
    }
    
    // MARK: - Icon Support
    
    func setIcon(_ image: UIImage?, position: IconPosition = .left, spacing: CGFloat = 8) {
        guard let image = image else {
            setImage(nil, for: .normal)
            return
        }
        
        setImage(image.withRenderingMode(.alwaysTemplate), for: .normal)
        imageView?.tintColor = titleColor(for: .normal)
        
        switch position {
        case .left:
            semanticContentAttribute = .forceLeftToRight
            imageEdgeInsets = UIEdgeInsets(top: 0, left: -spacing/2, bottom: 0, right: spacing/2)
            titleEdgeInsets = UIEdgeInsets(top: 0, left: spacing/2, bottom: 0, right: -spacing/2)
        case .right:
            semanticContentAttribute = .forceRightToLeft
            imageEdgeInsets = UIEdgeInsets(top: 0, left: spacing/2, bottom: 0, right: -spacing/2)
            titleEdgeInsets = UIEdgeInsets(top: 0, left: -spacing/2, bottom: 0, right: spacing/2)
        case .top:
            let imageSize = image.size
            let titleSize = titleLabel?.intrinsicContentSize ?? .zero
            
            imageEdgeInsets = UIEdgeInsets(
                top: -(titleSize.height + spacing),
                left: 0,
                bottom: 0,
                right: -titleSize.width
            )
            
            titleEdgeInsets = UIEdgeInsets(
                top: 0,
                left: -imageSize.width,
                bottom: -(imageSize.height + spacing),
                right: 0
            )
        case .bottom:
            let imageSize = image.size
            let titleSize = titleLabel?.intrinsicContentSize ?? .zero
            
            imageEdgeInsets = UIEdgeInsets(
                top: 0,
                left: 0,
                bottom: -(titleSize.height + spacing),
                right: -titleSize.width
            )
            
            titleEdgeInsets = UIEdgeInsets(
                top: -(imageSize.height + spacing),
                left: -imageSize.width,
                bottom: 0,
                right: 0
            )
        }
    }
}

// MARK: - Icon Position
enum IconPosition {
    case left
    case right
    case top
    case bottom
}

// MARK: - Button Factory
extension CustomButton {
    
    /// 创建主要按钮
    static func primary(title: String, size: ButtonSize = .medium) -> CustomButton {
        return CustomButton(title: title, style: .primary, size: size)
    }
    
    /// 创建次要按钮
    static func secondary(title: String, size: ButtonSize = .medium) -> CustomButton {
        return CustomButton(title: title, style: .secondary, size: size)
    }
    
    /// 创建轮廓按钮
    static func outline(title: String, size: ButtonSize = .medium) -> CustomButton {
        return CustomButton(title: title, style: .outline, size: size)
    }
    
    /// 创建文本按钮
    static func text(title: String, size: ButtonSize = .medium) -> CustomButton {
        return CustomButton(title: title, style: .text, size: size)
    }
    
    /// 创建危险按钮
    static func destructive(title: String, size: ButtonSize = .medium) -> CustomButton {
        return CustomButton(title: title, style: .destructive, size: size)
    }
    
    /// 创建成功按钮
    static func success(title: String, size: ButtonSize = .medium) -> CustomButton {
        return CustomButton(title: title, style: .success, size: size)
    }
    
    /// 创建警告按钮
    static func warning(title: String, size: ButtonSize = .medium) -> CustomButton {
        return CustomButton(title: title, style: .warning, size: size)
    }
    
    /// 创建带图标的按钮
    static func withIcon(title: String, 
                        icon: UIImage?, 
                        style: ButtonStyle = .primary, 
                        size: ButtonSize = .medium,
                        iconPosition: IconPosition = .left) -> CustomButton {
        let button = CustomButton(title: title, style: style, size: size)
        button.setIcon(icon, position: iconPosition)
        return button
    }
    
    /// 创建渐变按钮
    static func gradient(title: String, 
                        colors: [UIColor], 
                        size: ButtonSize = .medium) -> CustomButton {
        let button = CustomButton(title: title, style: .primary, size: size)
        button.setGradientBackground(colors: colors)
        return button
    }
}
