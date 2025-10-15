//
//  User.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import Foundation
import UIKit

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
    var lowStockThreshold: Double = 0.2 // 低库存阈值
    var expiryWarningDays: Int = 3 // 过期提醒天数
    var enableLocationServices: Bool = false
    var enablePushNotifications: Bool = true
    var enableInventoryReminders: Bool = true
    var enableRecommendationUpdates: Bool = true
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
    var mostUsedIngredients: [String] = [] // 存储ingredient ID
    var cocktailsMadeThisWeek: Int = 0
    var cocktailsMadeThisMonth: Int = 0
    var uniqueCocktailsMade: Set<String> = [] // 存储cocktail ID
    var totalMakingTime: Int = 0 // 总制作时间（分钟）
    var perfectRatings: Int = 0 // 5星评价次数
    var experimentsCount: Int = 0 // 创新尝试次数
    
    // 计算属性
    var averageMakingTime: Double {
        guard totalCocktailsMade > 0 else { return 0 }
        return Double(totalMakingTime) / Double(totalCocktailsMade)
    }
    
    var uniqueCocktailsCount: Int {
        return uniqueCocktailsMade.count
    }
    
    var perfectRatingPercentage: Double {
        guard totalCocktailsMade > 0 else { return 0 }
        return Double(perfectRatings) / Double(totalCocktailsMade) * 100
    }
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
    let points: Int // 成就积分
    let rarity: AchievementRarity
    
    init(id: UUID = UUID(),
         title: String,
         description: String,
         icon: String,
         category: AchievementCategory,
         requirement: Int,
         points: Int = 10,
         rarity: AchievementRarity = .common,
         progress: Int = 0,
         unlockedAt: Date? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.icon = icon
        self.category = category
        self.requirement = requirement
        self.points = points
        self.rarity = rarity
        self.progress = progress
        self.unlockedAt = unlockedAt
    }
}

// MARK: - 制作记录
struct CocktailMakingRecord: Codable, Identifiable {
    let id: UUID
    let cocktailId: String
    let cocktailName: String
    let madeAt: Date
    let rating: Double?
    let notes: String?
    let photoURL: String?
    let makingTime: Int? // 制作时间（分钟）
    let difficulty: Difficulty
    let wasSuccessful: Bool
    let ingredientsUsed: [String] // ingredient IDs
    
    init(id: UUID = UUID(),
         cocktailId: String,
         cocktailName: String,
         madeAt: Date = Date(),
         rating: Double? = nil,
         notes: String? = nil,
         photoURL: String? = nil,
         makingTime: Int? = nil,
         difficulty: Difficulty,
         wasSuccessful: Bool = true,
         ingredientsUsed: [String] = []) {
        self.id = id
        self.cocktailId = cocktailId
        self.cocktailName = cocktailName
        self.madeAt = madeAt
        self.rating = rating
        self.notes = notes
        self.photoURL = photoURL
        self.makingTime = makingTime
        self.difficulty = difficulty
        self.wasSuccessful = wasSuccessful
        self.ingredientsUsed = ingredientsUsed
    }
}

// MARK: - 枚举定义

enum Language: String, CaseIterable, Codable {
    case chinese = "中文"
    case english = "English"
    
    var code: String {
        switch self {
        case .chinese: return "zh"
        case .english: return "en"
        }
    }
}

enum AchievementCategory: String, CaseIterable, Codable {
    case beginner = "新手"
    case collector = "收集家"
    case expert = "专家"
    case social = "社交达人"
    case creative = "创新者"
    case consistent = "坚持者"
    case perfectionist = "完美主义者"
    
    var icon: String {
        switch self {
        case .beginner: return "🌱"
        case .collector: return "📦"
        case .expert: return "🎓"
        case .social: return "👥"
        case .creative: return "🎨"
        case .consistent: return "📅"
        case .perfectionist: return "⭐"
        }
    }
    
    var color: UIColor {
        switch self {
        case .beginner: return .systemGreen
        case .collector: return .systemBlue
        case .expert: return .systemPurple
        case .social: return .systemPink
        case .creative: return .systemOrange
        case .consistent: return .systemYellow
        case .perfectionist: return .systemRed
        }
    }
}

enum AchievementRarity: String, CaseIterable, Codable {
    case common = "普通"
    case rare = "稀有"
    case epic = "史诗"
    case legendary = "传说"
    
    var color: UIColor {
        switch self {
        case .common: return .systemGray
        case .rare: return .systemBlue
        case .epic: return .systemPurple
        case .legendary: return .systemYellow
        }
    }
    
    var multiplier: Double {
        switch self {
        case .common: return 1.0
        case .rare: return 1.5
        case .epic: return 2.0
        case .legendary: return 3.0
        }
    }
}

// MARK: - 扩展方法

extension User {
    // 获取用户等级
    var level: Int {
        let totalPoints = achievements.filter { $0.isUnlocked }.reduce(0) { $0 + $1.points }
        return max(1, totalPoints / 100) // 每100积分升一级
    }
    
    // 获取下一级所需积分
    var pointsToNextLevel: Int {
        let currentPoints = achievements.filter { $0.isUnlocked }.reduce(0) { $0 + $1.points }
        let nextLevelPoints = level * 100
        return nextLevelPoints - currentPoints
    }
    
    // 获取用户称号
    var title: String {
        let level = self.level
        switch level {
        case 1...5: return "调酒新手"
        case 6...10: return "调酒爱好者"
        case 11...20: return "调酒达人"
        case 21...35: return "调酒专家"
        case 36...50: return "调酒大师"
        default: return "传奇调酒师"
        }
    }
    
    // 更新统计数据
    mutating func recordCocktailMade(_ record: CocktailMakingRecord) {
        statistics.totalCocktailsMade += 1
        statistics.uniqueCocktailsMade.insert(record.cocktailId)
        statistics.lastMadeDate = record.madeAt
        
        if let makingTime = record.makingTime {
            statistics.totalMakingTime += makingTime
        }
        
        if let rating = record.rating, rating >= 5.0 {
            statistics.perfectRatings += 1
        }
        
        // 更新连续天数
        updateConsecutiveDays()
        
        // 更新本周和本月统计
        updateWeeklyMonthlyStats()
        
        updatedAt = Date()
    }
    
    // 更新连续天数
    private mutating func updateConsecutiveDays() {
        guard let lastMade = statistics.lastMadeDate else {
            statistics.consecutiveDays = 1
            return
        }
        
        let calendar = Calendar.current
        let today = Date()
        
        if calendar.isDate(lastMade, inSameDayAs: today) {
            // 今天已经制作过，不增加连续天数
            return
        } else if calendar.isDate(lastMade, equalTo: calendar.date(byAdding: .day, value: -1, to: today)!, toGranularity: .day) {
            // 昨天制作过，连续天数+1
            statistics.consecutiveDays += 1
        } else {
            // 中断了，重新开始
            statistics.consecutiveDays = 1
        }
    }
    
    // 更新周月统计
    private mutating func updateWeeklyMonthlyStats() {
        // 这里应该基于实际的制作记录来计算
        // 简化实现，实际应该查询数据库
        statistics.cocktailsMadeThisWeek += 1
        statistics.cocktailsMadeThisMonth += 1
    }
    
    // 解锁成就
    mutating func unlockAchievement(_ achievementId: UUID) {
        if let index = achievements.firstIndex(where: { $0.id == achievementId }) {
            achievements[index] = Achievement(
                id: achievements[index].id,
                title: achievements[index].title,
                description: achievements[index].description,
                icon: achievements[index].icon,
                category: achievements[index].category,
                requirement: achievements[index].requirement,
                points: achievements[index].points,
                rarity: achievements[index].rarity,
                progress: achievements[index].requirement,
                unlockedAt: Date()
            )
            updatedAt = Date()
        }
    }
    
    // 更新成就进度
    mutating func updateAchievementProgress(_ achievementId: UUID, progress: Int) {
        if let index = achievements.firstIndex(where: { $0.id == achievementId }) {
            achievements[index].progress = min(progress, achievements[index].requirement)
            updatedAt = Date()
        }
    }
}

extension UserStatistics {
    // 获取制作效率评级
    var efficiencyRating: String {
        let avgTime = averageMakingTime
        switch avgTime {
        case 0..<3: return "闪电快手"
        case 3..<5: return "效率达人"
        case 5..<8: return "稳步前进"
        case 8..<12: return "细致入微"
        default: return "慢工出细活"
        }
    }
    
    // 获取专业度评级
    var expertiseLevel: String {
        let uniqueCount = uniqueCocktailsCount
        switch uniqueCount {
        case 0..<5: return "初学者"
        case 5..<15: return "爱好者"
        case 15..<30: return "达人"
        case 30..<50: return "专家"
        default: return "大师"
        }
    }
}

// MARK: - 示例数据

extension Achievement {
    static let predefinedAchievements: [Achievement] = [
        // 新手成就
        Achievement(
            title: "初次尝试",
            description: "制作你的第一杯鸡尾酒",
            icon: "🥇",
            category: .beginner,
            requirement: 1,
            points: 10,
            rarity: .common
        ),
        
        Achievement(
            title: "调酒新手",
            description: "制作5杯不同的鸡尾酒",
            icon: "🌟",
            category: .beginner,
            requirement: 5,
            points: 25,
            rarity: .common
        ),
        
        Achievement(
            title: "入门完成",
            description: "制作10杯鸡尾酒",
            icon: "🎯",
            category: .beginner,
            requirement: 10,
            points: 50,
            rarity: .rare
        ),
        
        // 收集家成就
        Achievement(
            title: "材料收集家",
            description: "收集20种不同的调酒材料",
            icon: "📦",
            category: .collector,
            requirement: 20,
            points: 30,
            rarity: .common
        ),
        
        Achievement(
            title: "库存大师",
            description: "同时拥有50种调酒材料",
            icon: "🏪",
            category: .collector,
            requirement: 50,
            points: 75,
            rarity: .epic
        ),
        
        Achievement(
            title: "全能收藏家",
            description: "收集每个分类的材料",
            icon: "🌈",
            category: .collector,
            requirement: 12, // 12个分类
            points: 100,
            rarity: .legendary
        ),
        
        // 专家成就
        Achievement(
            title: "经典大师",
            description: "制作所有经典鸡尾酒",
            icon: "🎓",
            category: .expert,
            requirement: 15,
            points: 80,
            rarity: .epic
        ),
        
        Achievement(
            title: "完美主义者",
            description: "连续10次获得5星评价",
            icon: "⭐",
            category: .perfectionist,
            requirement: 10,
            points: 60,
            rarity: .rare
        ),
        
        Achievement(
            title: "速度之王",
            description: "在2分钟内完成一杯鸡尾酒",
            icon: "⚡",
            category: .expert,
            requirement: 1,
            points: 40,
            rarity: .rare
        ),
        
        // 坚持者成就
        Achievement(
            title: "每日调酒",
            description: "连续7天制作鸡尾酒",
            icon: "📅",
            category: .consistent,
            requirement: 7,
            points: 35,
            rarity: .common
        ),
        
        Achievement(
            title: "月度达人",
            description: "一个月内制作30杯鸡尾酒",
            icon: "📆",
            category: .consistent,
            requirement: 30,
            points: 70,
            rarity: .rare
        ),
        
        Achievement(
            title: "年度大师",
            description: "一年内制作365杯鸡尾酒",
            icon: "🗓️",
            category: .consistent,
            requirement: 365,
            points: 200,
            rarity: .legendary
        ),
        
        // 创新者成就
        Achievement(
            title: "创新尝试",
            description: "尝试制作创新类鸡尾酒",
            icon: "🧪",
            category: .creative,
            requirement: 5,
            points: 25,
            rarity: .common
        ),
        
        Achievement(
            title: "口味探索家",
            description: "尝试所有口味类型的鸡尾酒",
            icon: "🎨",
            category: .creative,
            requirement: 10, // 10种口味
            points: 55,
            rarity: .rare
        ),
        
        // 社交成就
        Achievement(
            title: "分享达人",
            description: "分享10次制作成果",
            icon: "📱",
            category: .social,
            requirement: 10,
            points: 30,
            rarity: .common
        )
    ]
}

extension User {
    static let sampleUser = User(
        name: "调酒爱好者",
        email: "mixmaster@example.com"
    )
}
