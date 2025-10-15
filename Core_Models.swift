// MixLife App - 核心数据模型
// 这些是应用的核心数据结构定义

import Foundation
import UIKit

// MARK: - 鸡尾酒模型
struct Cocktail: Codable, Identifiable {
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
}

// MARK: - 鸡尾酒材料关联
struct CocktailIngredient: Codable, Identifiable {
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
}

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
        self.location = location
        self.notes = notes
    }
}

// MARK: - 用户模型
struct User: Codable {
    let id: UUID
    var name: String
    var avatar: String?
    var email: String?
    var preferences: UserPreferences
    var statistics: UserStatistics
    var achievements: [Achievement]
    let createdAt: Date
    var updatedAt: Date
    
    init(id: UUID = UUID(),
         name: String,
         avatar: String? = nil,
         email: String? = nil) {
        self.id = id
        self.name = name
        self.avatar = avatar
        self.email = email
        self.preferences = UserPreferences()
        self.statistics = UserStatistics()
        self.achievements = []
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - 用户偏好设置
struct UserPreferences: Codable {
    var isDarkMode: Bool = false
    var isNotificationEnabled: Bool = true
    var preferredMeasurementUnit: MeasurementUnit = .ml
    var language: Language = .chinese
    var favoriteCategories: [CocktailCategory] = []
    var allergens: [String] = [] // 过敏原
    var isAlcoholFree: Bool = false // 是否只看无酒精饮品
    var difficultyPreference: Difficulty? = nil
    var autoSyncEnabled: Bool = true
}

// MARK: - 用户统计
struct UserStatistics: Codable {
    var totalCocktailsMade: Int = 0
    var totalIngredientsPurchased: Int = 0
    var favoriteCategory: CocktailCategory?
    var averageRating: Double = 0.0
    var consecutiveDays: Int = 0
    var lastMadeDate: Date?
    var totalSpent: Double = 0.0
    var mostUsedIngredients: [Ingredient] = []
}

// MARK: - 成就系统
struct Achievement: Codable, Identifiable {
    let id: UUID
    let title: String
    let description: String
    let icon: String
    let category: AchievementCategory
    let requirement: Int
    var progress: Int = 0
    var isUnlocked: Bool { progress >= requirement }
    let unlockedAt: Date?
    
    init(id: UUID = UUID(),
         title: String,
         description: String,
         icon: String,
         category: AchievementCategory,
         requirement: Int,
         progress: Int = 0,
         unlockedAt: Date? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.icon = icon
        self.category = category
        self.requirement = requirement
        self.progress = progress
        self.unlockedAt = unlockedAt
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
}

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
}

enum StorageLocation: String, CaseIterable, Codable {
    case refrigerator = "冰箱"
    case freezer = "冷冻室"
    case pantry = "储藏室"
    case bar = "吧台"
    case cellar = "酒窖"
    case cabinet = "橱柜"
}

enum Language: String, CaseIterable, Codable {
    case chinese = "中文"
    case english = "English"
}

enum AchievementCategory: String, CaseIterable, Codable {
    case beginner = "新手"
    case collector = "收集家"
    case expert = "专家"
    case social = "社交达人"
    case creative = "创新者"
}

enum ShoppingPriority: String, CaseIterable, Codable {
    case high = "高优先级"
    case medium = "中优先级"
    case low = "低优先级"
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
}

extension InventoryItem {
    // 获取库存状态
    var stockStatus: StockStatus {
        if isExpired { return .expired }
        if isExpiringSoon { return .expiringSoon }
        if isLowStock { return .low }
        return .adequate
    }
    
    enum StockStatus {
        case adequate, low, expiringSoon, expired
        
        var color: UIColor {
            switch self {
            case .adequate: return .systemGreen
            case .low: return .systemYellow
            case .expiringSoon: return .systemOrange
            case .expired: return .systemRed
            }
        }
        
        var description: String {
            switch self {
            case .adequate: return "充足"
            case .low: return "不足"
            case .expiringSoon: return "即将过期"
            case .expired: return "已过期"
            }
        }
    }
}

// MARK: - 示例数据

extension Cocktail {
    static let sampleData: [Cocktail] = [
        Cocktail(
            name: "莫吉托",
            nameEN: "Mojito",
            description: "古巴经典鸡尾酒，清爽的薄荷香味配上朗姆酒的醇厚",
            imageURL: "mojito_image",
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
                )
            ],
            instructions: [
                "在高球杯中放入薄荷叶",
                "加入白糖和青柠汁，用调酒棒轻压薄荷叶",
                "加入碎冰至杯子2/3满",
                "倒入白朗姆酒",
                "用苏打水补满，轻轻搅拌",
                "用薄荷叶装饰，插入吸管"
            ],
            category: .classic,
            tags: ["清爽", "薄荷", "夏日"],
            rating: 4.8,
            reviewCount: 1250,
            alcoholContent: 12.5,
            calories: 168,
            glassType: .highball,
            garnish: "薄荷叶",
            origin: "古巴"
        )
    ]
}

extension Ingredient {
    static let sampleIngredients: [Ingredient] = [
        Ingredient(
            name: "白朗姆酒",
            nameEN: "White Rum",
            category: .spirits,
            description: "清淡的朗姆酒，适合调制各种鸡尾酒",
            alcoholContent: 40.0,
            flavor: .sweet,
            color: "透明",
            commonBrands: ["Bacardi", "Captain Morgan", "Havana Club"],
            storageInstructions: "常温避光保存",
            shelfLife: 1825, // 5年
            averagePrice: 89.0,
            isAlcoholic: true
        ),
        Ingredient(
            name: "薄荷叶",
            nameEN: "Mint Leaves",
            category: .herbs,
            description: "新鲜的薄荷叶，为鸡尾酒增添清香",
            flavor: .herbal,
            color: "绿色",
            storageInstructions: "冰箱冷藏保存",
            shelfLife: 7,
            averagePrice: 5.0,
            isAlcoholic: false
        )
    ]
}
