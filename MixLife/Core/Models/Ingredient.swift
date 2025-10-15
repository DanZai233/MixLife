//
//  Ingredient.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import Foundation
import UIKit

// MARK: - 材料模型
struct Ingredient: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let nameEN: String
    let category: IngredientCategory
    let description: String?
    let imageURL: String?
    let alcoholContent: Double? // 酒精度 (0-100)
    let flavor: FlavorProfile?
    let color: String? // 颜色描述
    let commonBrands: [String]? // 常见品牌
    let storageInstructions: String? // 储存说明
    let shelfLife: Int? // 保质期(天)
    let averagePrice: Double? // 平均价格
    let isAlcoholic: Bool
    let createdAt: Date
    
    init(id: UUID = UUID(),
         name: String,
         nameEN: String,
         category: IngredientCategory,
         description: String? = nil,
         imageURL: String? = nil,
         alcoholContent: Double? = nil,
         flavor: FlavorProfile? = nil,
         color: String? = nil,
         commonBrands: [String]? = nil,
         storageInstructions: String? = nil,
         shelfLife: Int? = nil,
         averagePrice: Double? = nil,
         isAlcoholic: Bool = false) {
        self.id = id
        self.name = name
        self.nameEN = nameEN
        self.category = category
        self.description = description
        self.imageURL = imageURL
        self.alcoholContent = alcoholContent
        self.flavor = flavor
        self.color = color
        self.commonBrands = commonBrands
        self.storageInstructions = storageInstructions
        self.shelfLife = shelfLife
        self.averagePrice = averagePrice
        self.isAlcoholic = isAlcoholic
        self.createdAt = Date()
    }
    
    // Hashable 实现
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: Ingredient, rhs: Ingredient) -> Bool {
        return lhs.id == rhs.id
    }
}

// MARK: - 枚举定义

enum IngredientCategory: String, CaseIterable, Codable {
    case spirits = "烈酒"
    case liqueurs = "利口酒"
    case wine = "葡萄酒"
    case beer = "啤酒"
    case fruits = "水果"
    case herbs = "香草香料"
    case syrups = "糖浆"
    case bitters = "苦精"
    case mixers = "调和剂"
    case garnishes = "装饰品"
    case dairy = "乳制品"
    case others = "其他"
    
    var icon: String {
        switch self {
        case .spirits: return "🥃"
        case .liqueurs: return "🍾"
        case .wine: return "🍷"
        case .beer: return "🍺"
        case .fruits: return "🍋"
        case .herbs: return "🌿"
        case .syrups: return "🍯"
        case .bitters: return "💧"
        case .mixers: return "🥤"
        case .garnishes: return "🍒"
        case .dairy: return "🥛"
        case .others: return "📦"
        }
    }
    
    var color: UIColor {
        switch self {
        case .spirits: return UIColor.systemBrown
        case .liqueurs: return UIColor.systemPurple
        case .wine: return UIColor.systemRed
        case .beer: return UIColor.systemYellow
        case .fruits: return UIColor.systemOrange
        case .herbs: return UIColor.systemGreen
        case .syrups: return UIColor.systemYellow
        case .bitters: return UIColor.systemBrown
        case .mixers: return UIColor.systemBlue
        case .garnishes: return UIColor.systemPink
        case .dairy: return UIColor.systemGray
        case .others: return UIColor.systemGray2
        }
    }
}

enum MeasurementUnit: String, CaseIterable, Codable {
    case ml = "毫升"
    case oz = "盎司"
    case cup = "杯"
    case tsp = "茶匙"
    case tbsp = "汤匙"
    case dash = "少许"
    case splash = "一点"
    case piece = "个"
    case slice = "片"
    case sprig = "枝"
    case drop = "滴"
    
    var abbreviation: String {
        switch self {
        case .ml: return "ml"
        case .oz: return "oz"
        case .cup: return "杯"
        case .tsp: return "tsp"
        case .tbsp: return "tbsp"
        case .dash: return "dash"
        case .splash: return "splash"
        case .piece: return "个"
        case .slice: return "片"
        case .sprig: return "枝"
        case .drop: return "滴"
        }
    }
    
    // 转换为毫升（用于计算）
    var toMilliliters: Double? {
        switch self {
        case .ml: return 1.0
        case .oz: return 29.5735
        case .cup: return 240.0
        case .tsp: return 5.0
        case .tbsp: return 15.0
        case .dash: return 0.6
        case .splash: return 5.0
        default: return nil // 无法转换的单位
        }
    }
}

enum FlavorProfile: String, CaseIterable, Codable {
    case sweet = "甜味"
    case sour = "酸味"
    case bitter = "苦味"
    case salty = "咸味"
    case spicy = "辛辣"
    case herbal = "草本"
    case fruity = "果香"
    case floral = "花香"
    case smoky = "烟熏"
    case creamy = "奶香"
    
    var color: UIColor {
        switch self {
        case .sweet: return UIColor.systemPink
        case .sour: return UIColor.systemYellow
        case .bitter: return UIColor.systemBrown
        case .salty: return UIColor.systemGray
        case .spicy: return UIColor.systemRed
        case .herbal: return UIColor.systemGreen
        case .fruity: return UIColor.systemOrange
        case .floral: return UIColor.systemPurple
        case .smoky: return UIColor.systemGray2
        case .creamy: return UIColor.systemYellow
        }
    }
}

enum StorageLocation: String, CaseIterable, Codable {
    case refrigerator = "冰箱"
    case freezer = "冷冻室"
    case pantry = "储藏室"
    case bar = "吧台"
    case cellar = "酒窖"
    case cabinet = "橱柜"
    
    var icon: String {
        switch self {
        case .refrigerator: return "❄️"
        case .freezer: return "🧊"
        case .pantry: return "🏠"
        case .bar: return "🍸"
        case .cellar: return "🍷"
        case .cabinet: return "🗄️"
        }
    }
}

// MARK: - 扩展方法

extension Ingredient {
    // 获取显示名称
    var displayName: String {
        return name
    }
    
    // 获取分类图标
    var categoryIcon: String {
        return category.icon
    }
    
    // 获取酒精度显示文本
    var alcoholContentText: String? {
        guard let alcoholContent = alcoholContent else { return nil }
        return String(format: "%.1f%%", alcoholContent)
    }
    
    // 获取价格显示文本
    var priceText: String? {
        guard let price = averagePrice else { return nil }
        return String(format: "¥%.0f", price)
    }
    
    // 获取保质期显示文本
    var shelfLifeText: String? {
        guard let days = shelfLife else { return nil }
        if days < 30 {
            return "\(days)天"
        } else if days < 365 {
            let months = days / 30
            return "\(months)个月"
        } else {
            let years = days / 365
            return "\(years)年"
        }
    }
    
    // 检查是否需要冷藏
    var needsRefrigeration: Bool {
        return category == .fruits || 
               category == .dairy || 
               (category == .herbs && shelfLife != nil && shelfLife! < 14)
    }
    
    // 获取推荐存储位置
    var recommendedStorage: StorageLocation {
        if needsRefrigeration {
            return .refrigerator
        } else if category == .spirits || category == .liqueurs {
            return .bar
        } else if category == .wine {
            return .cellar
        } else {
            return .pantry
        }
    }
}

// MARK: - 示例数据

extension Ingredient {
    static let sampleIngredients: [Ingredient] = [
        // 烈酒类
        Ingredient(
            name: "白朗姆酒",
            nameEN: "White Rum",
            category: .spirits,
            description: "清淡的朗姆酒，适合调制各种鸡尾酒",
            imageURL: "white_rum",
            alcoholContent: 40.0,
            flavor: .sweet,
            color: "透明",
            commonBrands: ["Bacardi", "Captain Morgan", "Havana Club"],
            storageInstructions: "常温避光保存",
            shelfLife: 1825, // 5年
            averagePrice: 89.0,
            isAlcoholic: true
        ),
        
        // 香草香料类
        Ingredient(
            name: "薄荷叶",
            nameEN: "Mint Leaves",
            category: .herbs,
            description: "新鲜的薄荷叶，为鸡尾酒增添清香",
            imageURL: "mint_leaves",
            flavor: .herbal,
            color: "绿色",
            storageInstructions: "冰箱冷藏保存",
            shelfLife: 7,
            averagePrice: 5.0,
            isAlcoholic: false
        ),
        
        // 水果类
        Ingredient(
            name: "青柠汁",
            nameEN: "Lime Juice",
            category: .fruits,
            description: "新鲜青柠榨取的汁液，酸味浓郁",
            imageURL: "lime_juice",
            flavor: .sour,
            color: "淡绿色",
            storageInstructions: "冰箱冷藏保存",
            shelfLife: 3,
            averagePrice: 8.0,
            isAlcoholic: false
        ),
        
        // 其他类
        Ingredient(
            name: "白糖",
            nameEN: "White Sugar",
            category: .others,
            description: "细白砂糖，用于调节甜度",
            imageURL: "white_sugar",
            flavor: .sweet,
            color: "白色",
            storageInstructions: "密封干燥保存",
            shelfLife: 730, // 2年
            averagePrice: 3.0,
            isAlcoholic: false
        ),
        
        // 调和剂类
        Ingredient(
            name: "苏打水",
            nameEN: "Soda Water",
            category: .mixers,
            description: "含气泡的碳酸水，增加清爽口感",
            imageURL: "soda_water",
            color: "透明",
            storageInstructions: "冰箱冷藏保存",
            shelfLife: 180, // 6个月
            averagePrice: 4.0,
            isAlcoholic: false
        ),
        
        // 龙舌兰酒
        Ingredient(
            name: "龙舌兰酒",
            nameEN: "Tequila",
            category: .spirits,
            description: "墨西哥特产烈酒，由蓝色龙舌兰酿制",
            imageURL: "tequila",
            alcoholContent: 40.0,
            flavor: .herbal,
            color: "透明或金黄色",
            commonBrands: ["Jose Cuervo", "Patron", "Don Julio"],
            storageInstructions: "常温避光保存",
            shelfLife: 1825, // 5年
            averagePrice: 120.0,
            isAlcoholic: true
        ),
        
        // 橙皮酒
        Ingredient(
            name: "橙皮酒",
            nameEN: "Triple Sec",
            category: .liqueurs,
            description: "橙味利口酒，甜味浓郁",
            imageURL: "triple_sec",
            alcoholContent: 20.0,
            flavor: .fruity,
            color: "透明",
            commonBrands: ["Cointreau", "Grand Marnier"],
            storageInstructions: "常温保存",
            shelfLife: 1095, // 3年
            averagePrice: 65.0,
            isAlcoholic: true
        ),
        
        // 盐
        Ingredient(
            name: "盐",
            nameEN: "Salt",
            category: .others,
            description: "细盐，用于杯口装饰和调味",
            imageURL: "salt",
            flavor: .salty,
            color: "白色",
            storageInstructions: "密封干燥保存",
            shelfLife: 1825, // 5年
            averagePrice: 2.0,
            isAlcoholic: false
        ),
        
        // 金酒
        Ingredient(
            name: "金酒",
            nameEN: "Gin",
            category: .spirits,
            description: "以杜松子为主要香料的烈酒",
            imageURL: "gin",
            alcoholContent: 40.0,
            flavor: .herbal,
            color: "透明",
            commonBrands: ["Bombay", "Tanqueray", "Hendrick's"],
            storageInstructions: "常温避光保存",
            shelfLife: 1825, // 5年
            averagePrice: 95.0,
            isAlcoholic: true
        ),
        
        // 汤力水
        Ingredient(
            name: "汤力水",
            nameEN: "Tonic Water",
            category: .mixers,
            description: "含奎宁的碳酸水，带有独特的苦味",
            imageURL: "tonic_water",
            flavor: .bitter,
            color: "透明",
            commonBrands: ["Schweppes", "Fever-Tree"],
            storageInstructions: "冰箱冷藏保存",
            shelfLife: 180, // 6个月
            averagePrice: 6.0,
            isAlcoholic: false
        ),
        
        // 青柠角
        Ingredient(
            name: "青柠角",
            nameEN: "Lime Wedge",
            category: .garnishes,
            description: "切成角状的青柠，用于装饰和调味",
            imageURL: "lime_wedge",
            flavor: .sour,
            color: "绿色",
            storageInstructions: "冰箱冷藏保存",
            shelfLife: 5,
            averagePrice: 1.0,
            isAlcoholic: false
        ),
        
        // 伏特加
        Ingredient(
            name: "伏特加",
            nameEN: "Vodka",
            category: .spirits,
            description: "无色无味的中性烈酒",
            imageURL: "vodka",
            alcoholContent: 40.0,
            color: "透明",
            commonBrands: ["Grey Goose", "Absolut", "Smirnoff"],
            storageInstructions: "常温或冷冻保存",
            shelfLife: 1825, // 5年
            averagePrice: 85.0,
            isAlcoholic: true
        ),
        
        // 番茄汁
        Ingredient(
            name: "番茄汁",
            nameEN: "Tomato Juice",
            category: .mixers,
            description: "新鲜番茄榨取的汁液",
            imageURL: "tomato_juice",
            flavor: .salty,
            color: "红色",
            storageInstructions: "冰箱冷藏保存",
            shelfLife: 7,
            averagePrice: 8.0,
            isAlcoholic: false
        ),
        
        // 伍斯特酱
        Ingredient(
            name: "伍斯特酱",
            nameEN: "Worcestershire Sauce",
            category: .others,
            description: "英式调味酱，味道复杂",
            imageURL: "worcestershire_sauce",
            flavor: .salty,
            color: "深棕色",
            storageInstructions: "常温保存",
            shelfLife: 365,
            averagePrice: 12.0,
            isAlcoholic: false
        ),
        
        // 塔巴斯科辣椒酱
        Ingredient(
            name: "塔巴斯科辣椒酱",
            nameEN: "Tabasco Sauce",
            category: .others,
            description: "经典的辣椒酱，辛辣浓郁",
            imageURL: "tabasco_sauce",
            flavor: .spicy,
            color: "红色",
            storageInstructions: "常温保存",
            shelfLife: 730, // 2年
            averagePrice: 15.0,
            isAlcoholic: false
        ),
        
        // 黑胡椒
        Ingredient(
            name: "黑胡椒",
            nameEN: "Black Pepper",
            category: .herbs,
            description: "研磨的黑胡椒粉，用于调味",
            imageURL: "black_pepper",
            flavor: .spicy,
            color: "黑色",
            storageInstructions: "密封干燥保存",
            shelfLife: 365,
            averagePrice: 8.0,
            isAlcoholic: false
        ),
        
        // 蓝橙酒
        Ingredient(
            name: "蓝橙酒",
            nameEN: "Blue Curacao",
            category: .liqueurs,
            description: "蓝色的橙味利口酒",
            imageURL: "blue_curacao",
            alcoholContent: 15.0,
            flavor: .fruity,
            color: "蓝色",
            commonBrands: ["Bols", "DeKuyper"],
            storageInstructions: "常温保存",
            shelfLife: 1095, // 3年
            averagePrice: 45.0,
            isAlcoholic: true
        ),
        
        // 椰子糖浆
        Ingredient(
            name: "椰子糖浆",
            nameEN: "Coconut Syrup",
            category: .syrups,
            description: "椰子味的甜味糖浆",
            imageURL: "coconut_syrup",
            flavor: .sweet,
            color: "白色",
            storageInstructions: "冰箱冷藏保存",
            shelfLife: 180, // 6个月
            averagePrice: 25.0,
            isAlcoholic: false
        ),
        
        // 菠萝汁
        Ingredient(
            name: "菠萝汁",
            nameEN: "Pineapple Juice",
            category: .fruits,
            description: "新鲜菠萝榨取的汁液",
            imageURL: "pineapple_juice",
            flavor: .fruity,
            color: "黄色",
            storageInstructions: "冰箱冷藏保存",
            shelfLife: 5,
            averagePrice: 12.0,
            isAlcoholic: false
        )
    ]
}
