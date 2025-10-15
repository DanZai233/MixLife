//
//  Fonts.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import UIKit

// MARK: - App Fonts
extension UIFont {
    
    // MARK: - Font Weights
    
    /// 超细字体
    static func ultraLight(size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .ultraLight)
    }
    
    /// 细字体
    static func light(size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .light)
    }
    
    /// 常规字体
    static func regular(size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .regular)
    }
    
    /// 中等字体
    static func medium(size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .medium)
    }
    
    /// 半粗字体
    static func semibold(size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .semibold)
    }
    
    /// 粗字体
    static func bold(size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .bold)
    }
    
    /// 超粗字体
    static func heavy(size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .heavy)
    }
    
    /// 黑体
    static func black(size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size, weight: .black)
    }
    
    // MARK: - Typography Scale
    
    /// 大标题 - 34pt
    static var largeTitle: UIFont {
        return UIFont.systemFont(ofSize: 34, weight: .bold)
    }
    
    /// 标题1 - 28pt
    static var title1: UIFont {
        return UIFont.systemFont(ofSize: 28, weight: .bold)
    }
    
    /// 标题2 - 22pt
    static var title2: UIFont {
        return UIFont.systemFont(ofSize: 22, weight: .semibold)
    }
    
    /// 标题3 - 20pt
    static var title3: UIFont {
        return UIFont.systemFont(ofSize: 20, weight: .semibold)
    }
    
    /// 标题4 - 18pt
    static var title4: UIFont {
        return UIFont.systemFont(ofSize: 18, weight: .semibold)
    }
    
    /// 标题5 - 16pt
    static var title5: UIFont {
        return UIFont.systemFont(ofSize: 16, weight: .medium)
    }
    
    /// 正文 - 16pt
    static var body: UIFont {
        return UIFont.systemFont(ofSize: 16, weight: .regular)
    }
    
    /// 正文强调 - 16pt
    static var bodyEmphasized: UIFont {
        return UIFont.systemFont(ofSize: 16, weight: .medium)
    }
    
    /// 副标题 - 14pt
    static var subheadline: UIFont {
        return UIFont.systemFont(ofSize: 14, weight: .regular)
    }
    
    /// 脚注 - 13pt
    static var footnote: UIFont {
        return UIFont.systemFont(ofSize: 13, weight: .regular)
    }
    
    /// 说明文字 - 12pt
    static var caption1: UIFont {
        return UIFont.systemFont(ofSize: 12, weight: .regular)
    }
    
    /// 小说明文字 - 11pt
    static var caption2: UIFont {
        return UIFont.systemFont(ofSize: 11, weight: .regular)
    }
    
    // MARK: - Custom Fonts
    
    /// 数字字体（等宽）
    static func monospacedDigit(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        return UIFont.monospacedDigitSystemFont(ofSize: size, weight: weight)
    }
    
    /// 圆角字体
    static func rounded(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        if let descriptor = UIFont.systemFont(ofSize: size, weight: weight).fontDescriptor.withDesign(.rounded) {
            return UIFont(descriptor: descriptor, size: size)
        }
        return UIFont.systemFont(ofSize: size, weight: weight)
    }
    
    /// 衬线字体
    static func serif(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        if let descriptor = UIFont.systemFont(ofSize: size, weight: weight).fontDescriptor.withDesign(.serif) {
            return UIFont(descriptor: descriptor, size: size)
        }
        return UIFont.systemFont(ofSize: size, weight: weight)
    }
    
    // MARK: - App Specific Fonts
    
    /// 导航栏标题字体
    static var navigationTitle: UIFont {
        return UIFont.systemFont(ofSize: 18, weight: .semibold)
    }
    
    /// 导航栏大标题字体
    static var navigationLargeTitle: UIFont {
        return UIFont.systemFont(ofSize: 34, weight: .bold)
    }
    
    /// TabBar标题字体
    static var tabBarTitle: UIFont {
        return UIFont.systemFont(ofSize: 10, weight: .medium)
    }
    
    /// 按钮标题字体
    static var buttonTitle: UIFont {
        return UIFont.systemFont(ofSize: 16, weight: .semibold)
    }
    
    /// 小按钮标题字体
    static var smallButtonTitle: UIFont {
        return UIFont.systemFont(ofSize: 14, weight: .medium)
    }
    
    /// 卡片标题字体
    static var cardTitle: UIFont {
        return UIFont.systemFont(ofSize: 18, weight: .semibold)
    }
    
    /// 卡片副标题字体
    static var cardSubtitle: UIFont {
        return UIFont.systemFont(ofSize: 14, weight: .regular)
    }
    
    /// 列表项标题字体
    static var listItemTitle: UIFont {
        return UIFont.systemFont(ofSize: 16, weight: .medium)
    }
    
    /// 列表项副标题字体
    static var listItemSubtitle: UIFont {
        return UIFont.systemFont(ofSize: 14, weight: .regular)
    }
    
    /// 标签字体
    static var tag: UIFont {
        return UIFont.systemFont(ofSize: 12, weight: .medium)
    }
    
    /// 徽章字体
    static var badge: UIFont {
        return UIFont.systemFont(ofSize: 10, weight: .semibold)
    }
    
    /// 价格字体
    static var price: UIFont {
        return UIFont.monospacedDigitSystemFont(ofSize: 16, weight: .semibold)
    }
    
    /// 评分字体
    static var rating: UIFont {
        return UIFont.monospacedDigitSystemFont(ofSize: 14, weight: .medium)
    }
    
    /// 时间字体
    static var time: UIFont {
        return UIFont.monospacedDigitSystemFont(ofSize: 12, weight: .regular)
    }
    
    // MARK: - Dynamic Type Support
    
    /// 支持动态字体的标题
    static func preferredTitle1() -> UIFont {
        return UIFont.preferredFont(forTextStyle: .title1)
    }
    
    /// 支持动态字体的标题2
    static func preferredTitle2() -> UIFont {
        return UIFont.preferredFont(forTextStyle: .title2)
    }
    
    /// 支持动态字体的标题3
    static func preferredTitle3() -> UIFont {
        return UIFont.preferredFont(forTextStyle: .title3)
    }
    
    /// 支持动态字体的正文
    static func preferredBody() -> UIFont {
        return UIFont.preferredFont(forTextStyle: .body)
    }
    
    /// 支持动态字体的副标题
    static func preferredSubheadline() -> UIFont {
        return UIFont.preferredFont(forTextStyle: .subheadline)
    }
    
    /// 支持动态字体的脚注
    static func preferredFootnote() -> UIFont {
        return UIFont.preferredFont(forTextStyle: .footnote)
    }
    
    /// 支持动态字体的说明文字
    static func preferredCaption1() -> UIFont {
        return UIFont.preferredFont(forTextStyle: .caption1)
    }
    
    /// 支持动态字体的小说明文字
    static func preferredCaption2() -> UIFont {
        return UIFont.preferredFont(forTextStyle: .caption2)
    }
    
    // MARK: - Font Metrics
    
    /// 获取字体的行高
    var lineHeight: CGFloat {
        return lineHeight
    }
    
    /// 获取字体的基线偏移
    var baselineOffset: CGFloat {
        return descender
    }
    
    /// 获取字体的x高度
    var xHeight: CGFloat {
        return xHeight
    }
    
    /// 获取字体的大写字母高度
    var capHeight: CGFloat {
        return capHeight
    }
}

// MARK: - Font Styles
struct FontStyle {
    let font: UIFont
    let color: UIColor
    let lineSpacing: CGFloat
    let letterSpacing: CGFloat
    
    init(font: UIFont, 
         color: UIColor = .textPrimary, 
         lineSpacing: CGFloat = 0, 
         letterSpacing: CGFloat = 0) {
        self.font = font
        self.color = color
        self.lineSpacing = lineSpacing
        self.letterSpacing = letterSpacing
    }
    
    /// 转换为NSAttributedString的属性
    var attributes: [NSAttributedString.Key: Any] {
        var attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color
        ]
        
        if letterSpacing != 0 {
            attrs[.kern] = letterSpacing
        }
        
        if lineSpacing != 0 {
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.lineSpacing = lineSpacing
            attrs[.paragraphStyle] = paragraphStyle
        }
        
        return attrs
    }
}

// MARK: - Predefined Font Styles
extension FontStyle {
    
    /// 大标题样式
    static let largeTitle = FontStyle(
        font: .largeTitle,
        color: .textPrimary,
        lineSpacing: 2
    )
    
    /// 标题样式
    static let title = FontStyle(
        font: .title2,
        color: .textPrimary,
        lineSpacing: 1
    )
    
    /// 副标题样式
    static let subtitle = FontStyle(
        font: .title3,
        color: .textSecondary
    )
    
    /// 正文样式
    static let body = FontStyle(
        font: .body,
        color: .textPrimary,
        lineSpacing: 2
    )
    
    /// 说明文字样式
    static let caption = FontStyle(
        font: .caption1,
        color: .textSecondary
    )
    
    /// 强调文字样式
    static let emphasized = FontStyle(
        font: .bodyEmphasized,
        color: .primaryColor
    )
    
    /// 错误文字样式
    static let error = FontStyle(
        font: .footnote,
        color: .errorColor
    )
    
    /// 成功文字样式
    static let success = FontStyle(
        font: .footnote,
        color: .successColor
    )
    
    /// 警告文字样式
    static let warning = FontStyle(
        font: .footnote,
        color: .warningColor
    )
}

// MARK: - String Extensions
extension String {
    
    /// 使用指定样式创建NSAttributedString
    func styled(with style: FontStyle) -> NSAttributedString {
        return NSAttributedString(string: self, attributes: style.attributes)
    }
    
    /// 使用指定字体和颜色创建NSAttributedString
    func styled(font: UIFont, color: UIColor = .textPrimary) -> NSAttributedString {
        return NSAttributedString(string: self, attributes: [
            .font: font,
            .foregroundColor: color
        ])
    }
}

// MARK: - NSAttributedString Extensions
extension NSAttributedString {
    
    /// 添加字符间距
    func withLetterSpacing(_ spacing: CGFloat) -> NSAttributedString {
        let mutableString = NSMutableAttributedString(attributedString: self)
        mutableString.addAttribute(.kern, value: spacing, range: NSRange(location: 0, length: length))
        return mutableString
    }
    
    /// 添加行间距
    func withLineSpacing(_ spacing: CGFloat) -> NSAttributedString {
        let mutableString = NSMutableAttributedString(attributedString: self)
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = spacing
        mutableString.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: length))
        return mutableString
    }
    
    /// 添加删除线
    func withStrikethrough() -> NSAttributedString {
        let mutableString = NSMutableAttributedString(attributedString: self)
        mutableString.addAttribute(.strikethroughStyle, value: NSUnderlineStyle.single.rawValue, range: NSRange(location: 0, length: length))
        return mutableString
    }
    
    /// 添加下划线
    func withUnderline() -> NSAttributedString {
        let mutableString = NSMutableAttributedString(attributedString: self)
        mutableString.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: NSRange(location: 0, length: length))
        return mutableString
    }
}

// MARK: - Font Extensions for SwiftUI
#if canImport(SwiftUI)
import SwiftUI

@available(iOS 13.0, *)
extension Font {
    static let largeTitle = Font.system(size: 34, weight: .bold, design: .default)
    static let title1 = Font.system(size: 28, weight: .bold, design: .default)
    static let title2 = Font.system(size: 22, weight: .semibold, design: .default)
    static let title3 = Font.system(size: 20, weight: .semibold, design: .default)
    static let bodyText = Font.system(size: 16, weight: .regular, design: .default)
    static let caption = Font.system(size: 12, weight: .regular, design: .default)
}
#endif
