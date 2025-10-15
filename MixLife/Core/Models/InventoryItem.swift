//
//  InventoryItem.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import Foundation
import UIKit

// MARK: - 库存项目
struct InventoryItem: Codable, Identifiable {
    let id: UUID
    let ingredient: Ingredient
    var quantity: Double
    let unit: MeasurementUnit
    var expiryDate: Date?
    let purchaseDate: Date
    var purchasePrice: Double?
    var brand: String?
    var location: StorageLocation? // 存放位置
    var notes: String? // 备注
    var isLowStock: Bool { quantity <= lowStockThreshold }
    var isExpired: Bool { 
        guard let expiryDate = expiryDate else { return false }
        return expiryDate < Date() 
    }
    var isExpiringSoon: Bool {
        guard let expiryDate = expiryDate else { return false }
        let threeDaysFromNow = Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date()
        return expiryDate <= threeDaysFromNow && expiryDate >= Date()
    }
    
    private let lowStockThreshold: Double = 0.2 // 20%以下算库存不足
    
    init(id: UUID = UUID(),
         ingredient: Ingredient,
         quantity: Double,
         unit: MeasurementUnit,
         expiryDate: Date? = nil,
         purchaseDate: Date = Date(),
         purchasePrice: Double? = nil,
         brand: String? = nil,
         location: StorageLocation? = nil,
         notes: String? = nil) {
        self.id = id
        self.ingredient = ingredient
        self.quantity = quantity
        self.unit = unit
        self.expiryDate = expiryDate
        self.purchaseDate = purchaseDate
        self.purchasePrice = purchasePrice
        self.brand = brand
        self.location = location ?? ingredient.recommendedStorage
        self.notes = notes
    }
}

// MARK: - 库存统计
struct InventoryStats {
    let totalItems: Int
    let adequateStock: Int
    let lowStock: Int
    let outOfStock: Int
    let expiringSoon: Int
    let expired: Int
    let totalValue: Double
    let categoryCounts: [IngredientCategory: Int]
    
    init(items: [InventoryItem]) {
        self.totalItems = items.count
        self.adequateStock = items.filter { !$0.isLowStock && !$0.isExpired }.count
        self.lowStock = items.filter { $0.isLowStock && !$0.isExpired }.count
        self.outOfStock = items.filter { $0.quantity <= 0 }.count
        self.expiringSoon = items.filter { $0.isExpiringSoon }.count
        self.expired = items.filter { $0.isExpired }.count
        self.totalValue = items.compactMap { $0.purchasePrice }.reduce(0, +)
        
        var counts: [IngredientCategory: Int] = [:]
        for item in items {
            counts[item.ingredient.category, default: 0] += 1
        }
        self.categoryCounts = counts
    }
}

// MARK: - 扩展方法

extension InventoryItem {
    // 获取库存状态
    var stockStatus: StockStatus {
        if isExpired { return .expired }
        if isExpiringSoon { return .expiringSoon }
        if quantity <= 0 { return .outOfStock }
        if isLowStock { return .low }
        return .adequate
    }
    
    // 获取库存状态颜色
    var statusColor: UIColor {
        return stockStatus.color
    }
    
    // 获取库存状态描述
    var statusDescription: String {
        return stockStatus.description
    }
    
    // 获取数量显示文本
    var quantityText: String {
        let formatter = NumberFormatter()
        formatter.maximumFractionDigits = 1
        let quantityStr = formatter.string(from: NSNumber(value: quantity)) ?? "0"
        return "\(quantityStr) \(unit.abbreviation)"
    }
    
    // 获取过期日期显示文本
    var expiryText: String? {
        guard let expiryDate = expiryDate else { return nil }
        
        let formatter = DateFormatter()
        let calendar = Calendar.current
        let now = Date()
        
        if calendar.isDate(expiryDate, inSameDayAs: now) {
            return "今天到期"
        } else if calendar.isDate(expiryDate, equalTo: now, toGranularity: .day) {
            return "明天到期"
        } else if expiryDate < now {
            let days = calendar.dateComponents([.day], from: expiryDate, to: now).day ?? 0
            return "已过期 \(days) 天"
        } else {
            let days = calendar.dateComponents([.day], from: now, to: expiryDate).day ?? 0
            if days <= 7 {
                return "\(days) 天后到期"
            } else {
                formatter.dateStyle = .medium
                return "到期: \(formatter.string(from: expiryDate))"
            }
        }
    }
    
    // 获取购买日期显示文本
    var purchaseDateText: String {
        let formatter = DateFormatter()
        let calendar = Calendar.current
        let now = Date()
        
        if calendar.isDate(purchaseDate, inSameDayAs: now) {
            return "今天购买"
        } else if calendar.isDateInYesterday(purchaseDate) {
            return "昨天购买"
        } else {
            let days = calendar.dateComponents([.day], from: purchaseDate, to: now).day ?? 0
            if days <= 7 {
                return "\(days) 天前购买"
            } else if days <= 30 {
                let weeks = days / 7
                return "\(weeks) 周前购买"
            } else {
                formatter.dateStyle = .medium
                return "购买于: \(formatter.string(from: purchaseDate))"
            }
        }
    }
    
    // 获取价格显示文本
    var priceText: String? {
        guard let price = purchasePrice else { return nil }
        return String(format: "¥%.2f", price)
    }
    
    // 获取存储位置显示文本
    var locationText: String {
        return location?.rawValue ?? "未设置"
    }
    
    // 计算库存百分比（用于进度条显示）
    var stockPercentage: Double {
        // 这里需要一个基准值来计算百分比
        // 可以基于购买时的数量或者预设的满库存量
        let maxQuantity = quantity / max(0.1, 1.0 - Double(lowStockThreshold))
        return min(1.0, max(0.0, quantity / maxQuantity))
    }
    
    // 检查是否需要补货
    var needsRestock: Bool {
        return quantity <= 0 || isLowStock || isExpired
    }
    
    // 获取补货建议
    var restockSuggestion: String? {
        if quantity <= 0 {
            return "库存已用完，建议立即购买"
        } else if isExpired {
            return "已过期，建议更换新的"
        } else if isExpiringSoon {
            return "即将过期，建议尽快使用或更换"
        } else if isLowStock {
            return "库存不足，建议及时补充"
        }
        return nil
    }
    
    // 更新库存数量
    mutating func updateQuantity(_ newQuantity: Double) {
        self.quantity = max(0, newQuantity)
    }
    
    // 消耗库存
    mutating func consume(amount: Double) -> Bool {
        if quantity >= amount {
            quantity -= amount
            return true
        }
        return false
    }
    
    // 添加库存
    mutating func add(amount: Double) {
        quantity += amount
    }
}

// MARK: - 库存状态枚举

extension InventoryItem {
    enum StockStatus: CaseIterable {
        case adequate    // 充足
        case low        // 不足
        case outOfStock // 缺货
        case expiringSoon // 即将过期
        case expired    // 已过期
        
        var color: UIColor {
            switch self {
            case .adequate: return .systemGreen
            case .low: return .systemYellow
            case .outOfStock: return .systemRed
            case .expiringSoon: return .systemOrange
            case .expired: return .systemRed
            }
        }
        
        var description: String {
            switch self {
            case .adequate: return "充足"
            case .low: return "不足"
            case .outOfStock: return "缺货"
            case .expiringSoon: return "即将过期"
            case .expired: return "已过期"
            }
        }
        
        var icon: String {
            switch self {
            case .adequate: return "✅"
            case .low: return "⚠️"
            case .outOfStock: return "❌"
            case .expiringSoon: return "⏰"
            case .expired: return "🚫"
            }
        }
        
        var priority: Int {
            switch self {
            case .expired: return 4
            case .outOfStock: return 3
            case .expiringSoon: return 2
            case .low: return 1
            case .adequate: return 0
            }
        }
    }
}

// MARK: - 示例数据

extension InventoryItem {
    static let sampleData: [InventoryItem] = [
        // 烈酒类
        InventoryItem(
            ingredient: Ingredient.sampleIngredients[0], // 白朗姆酒
            quantity: 650,
            unit: .ml,
            expiryDate: Calendar.current.date(byAdding: .year, value: 2, to: Date()),
            purchaseDate: Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date(),
            purchasePrice: 89.0,
            brand: "Bacardi",
            location: .bar,
            notes: "生日礼物"
        ),
        
        InventoryItem(
            ingredient: Ingredient.sampleIngredients[8], // 金酒
            quantity: 300,
            unit: .ml,
            expiryDate: Calendar.current.date(byAdding: .year, value: 3, to: Date()),
            purchaseDate: Calendar.current.date(byAdding: .day, value: -15, to: Date()) ?? Date(),
            purchasePrice: 95.0,
            brand: "Bombay",
            location: .bar
        ),
        
        InventoryItem(
            ingredient: Ingredient.sampleIngredients[11], // 伏特加
            quantity: 200,
            unit: .ml,
            expiryDate: Calendar.current.date(byAdding: .year, value: 2, to: Date()),
            purchaseDate: Calendar.current.date(byAdding: .day, value: -45, to: Date()) ?? Date(),
            purchasePrice: 85.0,
            brand: "Grey Goose",
            location: .freezer,
            notes: "冷冻保存口感更佳"
        ),
        
        // 水果类
        InventoryItem(
            ingredient: Ingredient.sampleIngredients[10], // 青柠角
            quantity: 5,
            unit: .piece,
            expiryDate: Calendar.current.date(byAdding: .day, value: 3, to: Date()),
            purchaseDate: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date(),
            purchasePrice: 8.0,
            location: .refrigerator,
            notes: "新鲜度良好"
        ),
        
        InventoryItem(
            ingredient: Ingredient.sampleIngredients[2], // 青柠汁
            quantity: 150,
            unit: .ml,
            expiryDate: Calendar.current.date(byAdding: .day, value: 1, to: Date()),
            purchaseDate: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date(),
            purchasePrice: 8.0,
            location: .refrigerator,
            notes: "即将过期，尽快使用"
        ),
        
        // 香草香料类
        InventoryItem(
            ingredient: Ingredient.sampleIngredients[1], // 薄荷叶
            quantity: 0,
            unit: .piece,
            expiryDate: Calendar.current.date(byAdding: .day, value: -2, to: Date()),
            purchaseDate: Calendar.current.date(byAdding: .day, value: -9, to: Date()) ?? Date(),
            purchasePrice: 5.0,
            location: .refrigerator,
            notes: "已用完，需要购买"
        ),
        
        // 调和剂类
        InventoryItem(
            ingredient: Ingredient.sampleIngredients[4], // 苏打水
            quantity: 800,
            unit: .ml,
            expiryDate: Calendar.current.date(byAdding: .month, value: 4, to: Date()),
            purchaseDate: Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date(),
            purchasePrice: 12.0,
            location: .refrigerator,
            notes: "6瓶装"
        ),
        
        InventoryItem(
            ingredient: Ingredient.sampleIngredients[9], // 汤力水
            quantity: 600,
            unit: .ml,
            expiryDate: Calendar.current.date(byAdding: .month, value: 3, to: Date()),
            purchaseDate: Calendar.current.date(byAdding: .day, value: -10, to: Date()) ?? Date(),
            purchasePrice: 18.0,
            brand: "Schweppes",
            location: .refrigerator
        ),
        
        // 利口酒类
        InventoryItem(
            ingredient: Ingredient.sampleIngredients[6], // 橙皮酒
            quantity: 400,
            unit: .ml,
            expiryDate: Calendar.current.date(byAdding: .year, value: 1, to: Date()),
            purchaseDate: Calendar.current.date(byAdding: .month, value: -2, to: Date()) ?? Date(),
            purchasePrice: 65.0,
            brand: "Cointreau",
            location: .bar,
            notes: "高品质橙皮酒"
        ),
        
        // 其他类
        InventoryItem(
            ingredient: Ingredient.sampleIngredients[3], // 白糖
            quantity: 500,
            unit: .ml, // 这里用ml作为体积单位
            expiryDate: Calendar.current.date(byAdding: .year, value: 2, to: Date()),
            purchaseDate: Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date(),
            purchasePrice: 3.0,
            location: .pantry
        ),
        
        InventoryItem(
            ingredient: Ingredient.sampleIngredients[7], // 盐
            quantity: 200,
            unit: .ml,
            purchaseDate: Calendar.current.date(byAdding: .month, value: -3, to: Date()) ?? Date(),
            purchasePrice: 2.0,
            location: .pantry,
            notes: "细盐，适合杯口装饰"
        )
    ]
}
