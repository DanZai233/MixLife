//
//  Cocktail.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import Foundation
import UIKit

// MARK: - 鸡尾酒模型
struct Cocktail: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let nameEN: String
    let description: String
    let imageURL: String
    let difficulty: Difficulty
    let preparationTime: Int // 分钟
    let servings: Int // 份数
    let ingredients: [CocktailIngredient]
    let instructions: [String]
    let category: CocktailCategory
    let tags: [String]
    let rating: Double
    let reviewCount: Int
    let alcoholContent: Double? // 酒精度
    let calories: Int? // 卡路里
    let glassType: GlassType
    let garnish: String? // 装饰
    let origin: String? // 起源
    let createdAt: Date
    let updatedAt: Date
    
    init(id: UUID = UUID(),
         name: String,
         nameEN: String,
         description: String,
         imageURL: String,
         difficulty: Difficulty,
         preparationTime: Int,
         servings: Int = 1,
         ingredients: [CocktailIngredient],
         instructions: [String],
         category: CocktailCategory,
         tags: [String] = [],
         rating: Double = 0.0,
         reviewCount: Int = 0,
         alcoholContent: Double? = nil,
         calories: Int? = nil,
         glassType: GlassType,
         garnish: String? = nil,
         origin: String? = nil) {
        self.id = id
        self.name = name
        self.nameEN = nameEN
        self.description = description
        self.imageURL = imageURL
        self.difficulty = difficulty
        self.preparationTime = preparationTime
        self.servings = servings
        self.ingredients = ingredients
        self.instructions = instructions
        self.category = category
        self.tags = tags
        self.rating = rating
        self.reviewCount = reviewCount
        self.alcoholContent = alcoholContent
        self.calories = calories
        self.glassType = glassType
        self.garnish = garnish
        self.origin = origin
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    // Hashable 实现
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: Cocktail, rhs: Cocktail) -> Bool {
        return lhs.id == rhs.id
    }
}

// MARK: - 鸡尾酒材料关联
struct CocktailIngredient: Codable, Identifiable, Hashable {
    let id: UUID
    let ingredient: Ingredient
    let amount: Double
    let unit: MeasurementUnit
    let isOptional: Bool
    let preparation: String? // 如"切片"、"榨汁"等
    let substitutes: [Ingredient]? // 替代品
    
    init(id: UUID = UUID(),
         ingredient: Ingredient,
         amount: Double,
         unit: MeasurementUnit,
         isOptional: Bool = false,
         preparation: String? = nil,
         substitutes: [Ingredient]? = nil) {
        self.id = id
        self.ingredient = ingredient
        self.amount = amount
        self.unit = unit
        self.isOptional = isOptional
        self.preparation = preparation
        self.substitutes = substitutes
    }
    
    // Hashable 实现
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: CocktailIngredient, rhs: CocktailIngredient) -> Bool {
        return lhs.id == rhs.id
    }
}

// MARK: - 推荐结果
struct RecommendationResult {
    let availableCocktails: [CocktailMatch] // 可以制作的
    let almostAvailable: [CocktailMatch] // 差一两样材料的
    let shoppingList: [ShoppingItem] // 购物建议
    let trendingCocktails: [Cocktail] // 趋势推荐
}

struct CocktailMatch {
    let cocktail: Cocktail
    let matchPercentage: Double // 匹配度 0-1
    let missingIngredients: [Ingredient] // 缺失的材料
    let availableIngredients: [Ingredient] // 已有的材料
    let estimatedCost: Double? // 预估成本
}

struct ShoppingItem {
    let ingredient: Ingredient
    let estimatedPrice: Double?
    let unlocksCocktails: [Cocktail] // 购买后可解锁的鸡尾酒
    let priority: ShoppingPriority
    let nearbyStores: [String]? // 附近有售的商店
}

// MARK: - 枚举定义

enum Difficulty: String, CaseIterable, Codable {
    case easy = "简单"
    case medium = "中等"  
    case hard = "困难"
    case expert = "专家级"
    
    var stars: Int {
        switch self {
        case .easy: return 1
        case .medium: return 2
        case .hard: return 3
        case .expert: return 4
        }
    }
    
    var color: UIColor {
        switch self {
        case .easy: return .systemGreen
        case .medium: return .systemYellow
        case .hard: return .systemOrange
        case .expert: return .systemRed
        }
    }
    
    var icon: String {
        switch self {
        case .easy: return "⭐"
        case .medium: return "⭐⭐"
        case .hard: return "⭐⭐⭐"
        case .expert: return "⭐⭐⭐⭐"
        }
    }
}

enum CocktailCategory: String, CaseIterable, Codable {
    case classic = "经典鸡尾酒"
    case fruity = "果味鸡尾酒"
    case creamy = "奶昔类"
    case hot = "热饮"
    case mocktail = "无酒精"
    case innovative = "创新调酒"
    case seasonal = "季节特饮"
    case party = "派对调酒"
    
    var icon: String {
        switch self {
        case .classic: return "🍸"
        case .fruity: return "🍹"
        case .creamy: return "🥛"
        case .hot: return "☕"
        case .mocktail: return "🧃"
        case .innovative: return "🧪"
        case .seasonal: return "🍂"
        case .party: return "🎉"
        }
    }
    
    var color: UIColor {
        switch self {
        case .classic: return UIColor.systemBlue
        case .fruity: return UIColor.systemPink
        case .creamy: return UIColor.systemBrown
        case .hot: return UIColor.systemOrange
        case .mocktail: return UIColor.systemGreen
        case .innovative: return UIColor.systemPurple
        case .seasonal: return UIColor.systemYellow
        case .party: return UIColor.systemRed
        }
    }
}

enum GlassType: String, CaseIterable, Codable {
    case highball = "高球杯"
    case rocks = "古典杯"
    case martini = "马提尼杯"
    case coupe = "鸡尾酒杯"
    case wine = "红酒杯"
    case champagne = "香槟杯"
    case shot = "子弹杯"
    case hurricane = "飓风杯"
    case collins = "柯林斯杯"
    case margarita = "玛格丽特杯"
    
    var icon: String {
        switch self {
        case .highball: return "🥃"
        case .rocks: return "🥃"
        case .martini: return "🍸"
        case .coupe: return "🍸"
        case .wine: return "🍷"
        case .champagne: return "🥂"
        case .shot: return "🥃"
        case .hurricane: return "🍹"
        case .collins: return "🥤"
        case .margarita: return "🍹"
        }
    }
}

enum ShoppingPriority: String, CaseIterable, Codable {
    case high = "高优先级"
    case medium = "中优先级"
    case low = "低优先级"
    
    var color: UIColor {
        switch self {
        case .high: return .systemRed
        case .medium: return .systemOrange
        case .low: return .systemGreen
        }
    }
}

// MARK: - 扩展方法

extension Cocktail {
    // 计算可制作性
    func canMakeWith(inventory: [InventoryItem]) -> CocktailMatch {
        let inventoryIngredients = Set(inventory.map { $0.ingredient })
        let requiredIngredients = Set(ingredients.map { $0.ingredient })
        
        let available = requiredIngredients.intersection(inventoryIngredients)
        let missing = requiredIngredients.subtracting(inventoryIngredients)
        
        let matchPercentage = Double(available.count) / Double(requiredIngredients.count)
        
        return CocktailMatch(
            cocktail: self,
            matchPercentage: matchPercentage,
            missingIngredients: Array(missing),
            availableIngredients: Array(available),
            estimatedCost: missing.compactMap { $0.averagePrice }.reduce(0, +)
        )
    }
    
    // 获取显示用的标签
    var displayTags: [String] {
        var tags = self.tags
        tags.append(category.rawValue)
        tags.append(difficulty.rawValue)
        if let alcoholContent = alcoholContent, alcoholContent > 0 {
            tags.append("含酒精")
        } else {
            tags.append("无酒精")
        }
        return Array(Set(tags)).prefix(5).map { String($0) }
    }
    
    // 获取难度星级显示
    var difficultyStars: String {
        return String(repeating: "⭐", count: difficulty.stars)
    }
    
    // 获取评分显示
    var ratingText: String {
        return String(format: "%.1f", rating)
    }
    
    // 获取准备时间显示
    var preparationTimeText: String {
        return "\(preparationTime)分钟"
    }
    
    // 检查是否为无酒精饮品
    var isNonAlcoholic: Bool {
        return alcoholContent == nil || alcoholContent == 0
    }
    
    // 获取卡路里显示文本
    var caloriesText: String? {
        guard let calories = calories else { return nil }
        return "\(calories) 卡路里"
    }
}

// MARK: - 示例数据

extension Cocktail {
    static let sampleData: [Cocktail] = [
        // 莫吉托
        Cocktail(
            name: "莫吉托",
            nameEN: "Mojito",
            description: "古巴经典鸡尾酒，清爽的薄荷香味配上朗姆酒的醇厚，是夏日的完美选择。",
            imageURL: "mojito",
            difficulty: .easy,
            preparationTime: 5,
            ingredients: [
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[0], // 白朗姆酒
                    amount: 60,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[1], // 薄荷叶
                    amount: 10,
                    unit: .piece
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[2], // 青柠汁
                    amount: 30,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[3], // 白糖
                    amount: 2,
                    unit: .tsp
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[4], // 苏打水
                    amount: 100,
                    unit: .ml
                )
            ],
            instructions: [
                "在高球杯中放入薄荷叶",
                "加入白糖和青柠汁，用调酒棒轻压薄荷叶释放香味",
                "加入碎冰至杯子2/3满",
                "倒入白朗姆酒",
                "用苏打水补满，轻轻搅拌均匀",
                "用薄荷叶装饰，插入吸管即可享用"
            ],
            category: .classic,
            tags: ["清爽", "薄荷", "夏日", "古巴"],
            rating: 4.8,
            reviewCount: 1250,
            alcoholContent: 12.5,
            calories: 168,
            glassType: .highball,
            garnish: "薄荷叶",
            origin: "古巴"
        ),
        
        // 玛格丽特
        Cocktail(
            name: "玛格丽特",
            nameEN: "Margarita",
            description: "经典的龙舌兰鸡尾酒，酸甜平衡，是墨西哥最著名的鸡尾酒之一。",
            imageURL: "margarita",
            difficulty: .medium,
            preparationTime: 4,
            ingredients: [
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[5], // 龙舌兰酒
                    amount: 50,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[6], // 橙皮酒
                    amount: 25,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[2], // 青柠汁
                    amount: 25,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[7], // 盐
                    amount: 1,
                    unit: .dash,
                    preparation: "杯口装饰"
                )
            ],
            instructions: [
                "用青柠片擦拭玛格丽特杯口",
                "将杯口蘸取细盐做装饰",
                "在调酒器中加入冰块",
                "倒入龙舌兰酒、橙皮酒和青柠汁",
                "用力摇晃15秒",
                "过滤倒入准备好的杯中",
                "用青柠片装饰"
            ],
            category: .classic,
            tags: ["经典", "龙舌兰", "酸甜", "墨西哥"],
            rating: 4.6,
            reviewCount: 980,
            alcoholContent: 18.0,
            calories: 153,
            glassType: .margarita,
            garnish: "青柠片、盐边",
            origin: "墨西哥"
        ),
        
        // 金汤力
        Cocktail(
            name: "金汤力",
            nameEN: "Gin & Tonic",
            description: "简单经典的金酒调酒，清爽的汤力水配上金酒的植物香气。",
            imageURL: "gin_tonic",
            difficulty: .easy,
            preparationTime: 2,
            ingredients: [
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[8], // 金酒
                    amount: 50,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[9], // 汤力水
                    amount: 150,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[10], // 青柠角
                    amount: 2,
                    unit: .piece
                )
            ],
            instructions: [
                "在高球杯中加入冰块",
                "倒入金酒",
                "缓慢倒入汤力水",
                "轻轻搅拌一下",
                "用青柠角装饰并挤入少许青柠汁"
            ],
            category: .classic,
            tags: ["简单", "清爽", "经典", "英式"],
            rating: 4.4,
            reviewCount: 756,
            alcoholContent: 10.0,
            calories: 115,
            glassType: .highball,
            garnish: "青柠角",
            origin: "英国"
        ),
        
        // 血腥玛丽
        Cocktail(
            name: "血腥玛丽",
            nameEN: "Bloody Mary",
            description: "经典的早午餐鸡尾酒，丰富的香料和番茄汁的完美结合。",
            imageURL: "bloody_mary",
            difficulty: .medium,
            preparationTime: 6,
            ingredients: [
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[11], // 伏特加
                    amount: 45,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[12], // 番茄汁
                    amount: 120,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[13], // 伍斯特酱
                    amount: 3,
                    unit: .dash
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[14], // 塔巴斯科辣椒酱
                    amount: 2,
                    unit: .dash
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[2], // 青柠汁
                    amount: 15,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[7], // 盐
                    amount: 1,
                    unit: .dash
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[15], // 黑胡椒
                    amount: 1,
                    unit: .dash
                )
            ],
            instructions: [
                "在调酒杯中加入所有液体材料",
                "加入盐和黑胡椒调味",
                "轻轻搅拌均匀",
                "在高球杯中加入冰块",
                "倒入调好的鸡尾酒",
                "用芹菜杆和青柠片装饰"
            ],
            category: .classic,
            tags: ["早午餐", "香料", "番茄", "经典"],
            rating: 4.2,
            reviewCount: 432,
            alcoholContent: 12.0,
            calories: 125,
            glassType: .highball,
            garnish: "芹菜杆、青柠片",
            origin: "美国"
        ),
        
        // 蓝色夏威夷
        Cocktail(
            name: "蓝色夏威夷",
            nameEN: "Blue Hawaii",
            description: "热带风情的蓝色鸡尾酒，椰子和菠萝的香甜配上朗姆酒。",
            imageURL: "blue_hawaii",
            difficulty: .medium,
            preparationTime: 5,
            ingredients: [
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[0], // 白朗姆酒
                    amount: 30,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[16], // 蓝橙酒
                    amount: 15,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[17], // 椰子糖浆
                    amount: 15,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[18], // 菠萝汁
                    amount: 90,
                    unit: .ml
                ),
                CocktailIngredient(
                    ingredient: Ingredient.sampleIngredients[2], // 青柠汁
                    amount: 15,
                    unit: .ml
                )
            ],
            instructions: [
                "在调酒器中加入冰块",
                "倒入所有材料",
                "用力摇晃15秒",
                "在飓风杯中加入碎冰",
                "过滤倒入杯中",
                "用菠萝片和樱桃装饰"
            ],
            category: .fruity,
            tags: ["热带", "蓝色", "椰子", "菠萝"],
            rating: 4.5,
            reviewCount: 623,
            alcoholContent: 8.5,
            calories: 195,
            glassType: .hurricane,
            garnish: "菠萝片、樱桃",
            origin: "夏威夷"
        )
    ]
}
