//
//  Colors.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import UIKit

// MARK: - App Colors
extension UIColor {
    
    // MARK: - Primary Colors
    
    /// 主色调 - 珊瑚红
    static let primaryColor = UIColor { traitCollection in
        switch traitCollection.userInterfaceStyle {
        case .dark:
            return UIColor(red: 1.0, green: 0.47, blue: 0.47, alpha: 1.0) // #FF7979
        default:
            return UIColor(red: 1.0, green: 0.42, blue: 0.42, alpha: 1.0) // #FF6B6B
        }
    }
    
    /// 辅助色 - 青绿色
    static let accentColor = UIColor { traitCollection in
        switch traitCollection.userInterfaceStyle {
        case .dark:
            return UIColor(red: 0.33, green: 0.90, blue: 0.76, alpha: 1.0) // #55E6C1
        default:
            return UIColor(red: 0.31, green: 0.80, blue: 0.77, alpha: 1.0) // #4ECDC4
        }
    }
    
    // MARK: - Semantic Colors
    
    /// 成功色
    static let successColor = UIColor.systemGreen
    
    /// 警告色
    static let warningColor = UIColor.systemOrange
    
    /// 错误色
    static let errorColor = UIColor.systemRed
    
    /// 信息色
    static let infoColor = UIColor.systemBlue
    
    // MARK: - Background Colors
    
    /// 主背景色
    static let backgroundColor = UIColor.systemBackground
    
    /// 次级背景色
    static let secondaryBackgroundColor = UIColor.secondarySystemBackground
    
    /// 三级背景色
    static let tertiaryBackgroundColor = UIColor.tertiarySystemBackground
    
    /// 卡片背景色
    static let cardBackgroundColor = UIColor { traitCollection in
        switch traitCollection.userInterfaceStyle {
        case .dark:
            return UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1.0) // #1C1C1E
        default:
            return UIColor.white
        }
    }
    
    /// 分组背景色
    static let groupedBackgroundColor = UIColor.systemGroupedBackground
    
    // MARK: - Text Colors
    
    /// 主文字颜色
    static let textPrimary = UIColor.label
    
    /// 次级文字颜色
    static let textSecondary = UIColor.secondaryLabel
    
    /// 三级文字颜色
    static let textTertiary = UIColor.tertiaryLabel
    
    /// 占位符文字颜色
    static let textPlaceholder = UIColor.placeholderText
    
    // MARK: - Border Colors
    
    /// 分割线颜色
    static let separatorColor = UIColor.separator
    
    /// 边框颜色
    static let borderColor = UIColor { traitCollection in
        switch traitCollection.userInterfaceStyle {
        case .dark:
            return UIColor(red: 0.23, green: 0.23, blue: 0.26, alpha: 1.0) // #3A3A42
        default:
            return UIColor(red: 0.91, green: 0.91, blue: 0.91, alpha: 1.0) // #E8E8E8
        }
    }
    
    // MARK: - Category Colors
    
    /// 鸡尾酒分类颜色
    static func categoryColor(for category: CocktailCategory) -> UIColor {
        switch category {
        case .classic:
            return UIColor.systemBlue
        case .fruity:
            return UIColor.systemPink
        case .creamy:
            return UIColor.systemBrown
        case .hot:
            return UIColor.systemOrange
        case .mocktail:
            return UIColor.systemGreen
        case .innovative:
            return UIColor.systemPurple
        case .seasonal:
            return UIColor.systemYellow
        case .party:
            return UIColor.systemRed
        }
    }
    
    /// 材料分类颜色
    static func categoryColor(for category: IngredientCategory) -> UIColor {
        switch category {
        case .spirits:
            return UIColor.systemBrown
        case .liqueurs:
            return UIColor.systemPurple
        case .wine:
            return UIColor.systemRed
        case .beer:
            return UIColor.systemYellow
        case .fruits:
            return UIColor.systemOrange
        case .herbs:
            return UIColor.systemGreen
        case .syrups:
            return UIColor.systemYellow
        case .bitters:
            return UIColor.systemBrown
        case .mixers:
            return UIColor.systemBlue
        case .garnishes:
            return UIColor.systemPink
        case .dairy:
            return UIColor.systemGray
        case .others:
            return UIColor.systemGray2
        }
    }
    
    // MARK: - Status Colors
    
    /// 库存状态颜色
    static func stockStatusColor(for status: InventoryItem.StockStatus) -> UIColor {
        switch status {
        case .adequate:
            return UIColor.systemGreen
        case .low:
            return UIColor.systemYellow
        case .outOfStock:
            return UIColor.systemRed
        case .expiringSoon:
            return UIColor.systemOrange
        case .expired:
            return UIColor.systemRed
        }
    }
    
    /// 难度颜色
    static func difficultyColor(for difficulty: Difficulty) -> UIColor {
        switch difficulty {
        case .easy:
            return UIColor.systemGreen
        case .medium:
            return UIColor.systemYellow
        case .hard:
            return UIColor.systemOrange
        case .expert:
            return UIColor.systemRed
        }
    }
    
    // MARK: - Gradient Colors
    
    /// 主渐变色
    static let primaryGradient = [primaryColor, accentColor]
    
    /// 成功渐变色
    static let successGradient = [
        UIColor(red: 0.40, green: 0.87, blue: 0.40, alpha: 1.0), // #66DD66
        UIColor(red: 0.20, green: 0.80, blue: 0.20, alpha: 1.0)  // #33CC33
    ]
    
    /// 警告渐变色
    static let warningGradient = [
        UIColor(red: 1.0, green: 0.73, blue: 0.42, alpha: 1.0), // #FFBA6B
        UIColor(red: 1.0, green: 0.58, blue: 0.00, alpha: 1.0)  // #FF9500
    ]
    
    /// 错误渐变色
    static let errorGradient = [
        UIColor(red: 1.0, green: 0.47, blue: 0.47, alpha: 1.0), // #FF7979
        UIColor(red: 1.0, green: 0.31, blue: 0.31, alpha: 1.0)  // #FF4F4F
    ]
    
    // MARK: - Helper Methods
    
    /// 创建渐变层
    static func createGradientLayer(colors: [UIColor], frame: CGRect) -> CAGradientLayer {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = colors.map { $0.cgColor }
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.frame = frame
        return gradientLayer
    }
    
    /// 创建带透明度的颜色
    func withAlphaComponent(_ alpha: CGFloat) -> UIColor {
        return self.withAlphaComponent(alpha)
    }
    
    /// 获取颜色的十六进制字符串
    var hexString: String {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        let rgb = Int(red * 255) << 16 | Int(green * 255) << 8 | Int(blue * 255)
        return String(format: "#%06x", rgb)
    }
    
    /// 从十六进制字符串创建颜色
    convenience init?(hex: String) {
        let r, g, b, a: CGFloat
        
        if hex.hasPrefix("#") {
            let start = hex.index(hex.startIndex, offsetBy: 1)
            let hexColor = String(hex[start...])
            
            if hexColor.count == 6 {
                let scanner = Scanner(string: hexColor)
                var hexNumber: UInt64 = 0
                
                if scanner.scanHexInt64(&hexNumber) {
                    r = CGFloat((hexNumber & 0xff0000) >> 16) / 255
                    g = CGFloat((hexNumber & 0x00ff00) >> 8) / 255
                    b = CGFloat(hexNumber & 0x0000ff) / 255
                    a = 1.0
                    
                    self.init(red: r, green: g, blue: b, alpha: a)
                    return
                }
            }
        }
        
        return nil
    }
    
    /// 获取对比色（黑色或白色）
    var contrastColor: UIColor {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        let luminance = 0.299 * red + 0.587 * green + 0.114 * blue
        return luminance > 0.5 ? UIColor.black : UIColor.white
    }
    
    /// 调整颜色亮度
    func adjustBrightness(by percentage: CGFloat) -> UIColor {
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0
        
        if getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha) {
            brightness = max(0, min(1, brightness + percentage))
            return UIColor(hue: hue, saturation: saturation, brightness: brightness, alpha: alpha)
        }
        
        return self
    }
}

// MARK: - Color Palette
struct ColorPalette {
    
    // MARK: - Rating Colors
    static let ratingColors = [
        UIColor.systemRed,      // 1星
        UIColor.systemOrange,   // 2星
        UIColor.systemYellow,   // 3星
        UIColor.systemBlue,     // 4星
        UIColor.systemGreen     // 5星
    ]
    
    // MARK: - Achievement Rarity Colors
    static let rarityColors: [AchievementRarity: UIColor] = [
        .common: UIColor.systemGray,
        .rare: UIColor.systemBlue,
        .epic: UIColor.systemPurple,
        .legendary: UIColor.systemYellow
    ]
    
    // MARK: - Time of Day Colors
    static let timeColors = [
        UIColor(red: 1.0, green: 0.8, blue: 0.4, alpha: 1.0),  // 早晨
        UIColor(red: 0.4, green: 0.8, blue: 1.0, alpha: 1.0),  // 中午
        UIColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0),  // 傍晚
        UIColor(red: 0.2, green: 0.2, blue: 0.6, alpha: 1.0)   // 夜晚
    ]
    
    // MARK: - Seasonal Colors
    static let seasonalColors = [
        UIColor.systemGreen,    // 春季
        UIColor.systemYellow,   // 夏季
        UIColor.systemOrange,   // 秋季
        UIColor.systemBlue      // 冬季
    ]
}

// MARK: - Color Extensions for SwiftUI
#if canImport(SwiftUI)
import SwiftUI

@available(iOS 13.0, *)
extension Color {
    static let primaryColor = Color(UIColor.primaryColor)
    static let accentColor = Color(UIColor.accentColor)
    static let cardBackground = Color(UIColor.cardBackgroundColor)
    static let textPrimary = Color(UIColor.textPrimary)
    static let textSecondary = Color(UIColor.textSecondary)
}
#endif
