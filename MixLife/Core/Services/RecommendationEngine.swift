//
//  RecommendationEngine.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import Foundation
import Combine

// MARK: - 推荐引擎
class RecommendationEngine: ObservableObject {
    static let shared = RecommendationEngine()
    
    // MARK: - Published Properties
    
    @Published var currentRecommendations: RecommendationResult?
    @Published var isLoading = false
    
    // MARK: - Private Properties
    
    private var cancellables = Set<AnyCancellable>()
    private let dataManager = DataManager.shared
    
    // MARK: - Initialization
    
    private init() {
        setupDataObservers()
    }
    
    func initialize() {
        refreshRecommendations()
        print("✅ RecommendationEngine 初始化完成")
    }
    
    // MARK: - Public Methods
    
    func refreshRecommendations() {
        isLoading = true
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let recommendations = self?.generateRecommendations()
            
            DispatchQueue.main.async {
                self?.currentRecommendations = recommendations
                self?.isLoading = false
            }
        }
    }
    
    func getRecommendationsForUser() -> RecommendationResult? {
        return currentRecommendations
    }
    
    // MARK: - Recommendation Generation
    
    private func generateRecommendations() -> RecommendationResult {
        let (cocktails, inventory, user) = dataManager.getRecommendationData()
        
        // 1. 计算所有鸡尾酒的匹配度
        let cocktailMatches = cocktails.map { cocktail in
            cocktail.canMakeWith(inventory: inventory)
        }
        
        // 2. 分类推荐
        let availableCocktails = cocktailMatches
            .filter { $0.matchPercentage >= 1.0 }
            .sorted { $0.cocktail.rating > $1.cocktail.rating }
        
        let almostAvailable = cocktailMatches
            .filter { $0.matchPercentage >= 0.7 && $0.matchPercentage < 1.0 }
            .sorted { $0.matchPercentage > $1.matchPercentage }
        
        // 3. 生成购物清单
        let shoppingList = generateShoppingList(from: almostAvailable, user: user)
        
        // 4. 趋势推荐
        let trendingCocktails = generateTrendingRecommendations(
            cocktails: cocktails,
            user: user,
            exclude: Set(availableCocktails.map { $0.cocktail.id })
        )
        
        return RecommendationResult(
            availableCocktails: Array(availableCocktails.prefix(10)),
            almostAvailable: Array(almostAvailable.prefix(8)),
            shoppingList: Array(shoppingList.prefix(5)),
            trendingCocktails: Array(trendingCocktails.prefix(6))
        )
    }
    
    private func generateShoppingList(from almostAvailable: [CocktailMatch], user: User) -> [ShoppingItem] {
        var ingredientCounts: [Ingredient: Int] = [:]
        var ingredientCocktails: [Ingredient: [Cocktail]] = [:]
        
        // 统计缺失材料的频次
        for match in almostAvailable {
            for ingredient in match.missingIngredients {
                ingredientCounts[ingredient, default: 0] += 1
                ingredientCocktails[ingredient, default: []].append(match.cocktail)
            }
        }
        
        // 生成购物项目
        return ingredientCounts.map { ingredient, count in
            let priority: ShoppingPriority
            if count >= 3 {
                priority = .high
            } else if count >= 2 {
                priority = .medium
            } else {
                priority = .low
            }
            
            return ShoppingItem(
                ingredient: ingredient,
                estimatedPrice: ingredient.averagePrice,
                unlocksCocktails: ingredientCocktails[ingredient] ?? [],
                priority: priority,
                nearbyStores: generateNearbyStores(for: ingredient)
            )
        }.sorted { item1, item2 in
            if item1.priority.rawValue != item2.priority.rawValue {
                return item1.priority.rawValue > item2.priority.rawValue
            }
            return item1.unlocksCocktails.count > item2.unlocksCocktails.count
        }
    }
    
    private func generateTrendingRecommendations(cocktails: [Cocktail], user: User, exclude: Set<UUID>) -> [Cocktail] {
        let preferences = user.preferences
        
        // 基于用户偏好过滤
        var filtered = cocktails.filter { cocktail in
            !exclude.contains(cocktail.id) &&
            (!preferences.isAlcoholFree || cocktail.isNonAlcoholic) &&
            (preferences.difficultyPreference == nil || cocktail.difficulty == preferences.difficultyPreference) &&
            (preferences.favoriteCategories.isEmpty || preferences.favoriteCategories.contains(cocktail.category))
        }
        
        // 如果过滤后太少，放宽条件
        if filtered.count < 6 {
            filtered = cocktails.filter { !exclude.contains($0.id) }
        }
        
        // 按评分和流行度排序
        return filtered.sorted { cocktail1, cocktail2 in
            let score1 = calculateTrendingScore(cocktail1, user: user)
            let score2 = calculateTrendingScore(cocktail2, user: user)
            return score1 > score2
        }
    }
    
    private func calculateTrendingScore(_ cocktail: Cocktail, user: User) -> Double {
        var score = cocktail.rating * 10 // 基础评分
        
        // 用户偏好加分
        if user.preferences.favoriteCategories.contains(cocktail.category) {
            score += 20
        }
        
        // 难度偏好加分
        if let preferredDifficulty = user.preferences.difficultyPreference,
           cocktail.difficulty == preferredDifficulty {
            score += 15
        }
        
        // 季节性加分
        let currentMonth = Calendar.current.component(.month, from: Date())
        if isSeasonalCocktail(cocktail, month: currentMonth) {
            score += 10
        }
        
        // 新手友好加分
        if user.statistics.totalCocktailsMade < 10 && cocktail.difficulty == .easy {
            score += 25
        }
        
        // 评论数量加分
        score += Double(cocktail.reviewCount) * 0.01
        
        return score
    }
    
    private func isSeasonalCocktail(_ cocktail: Cocktail, month: Int) -> Bool {
        let summerMonths = [6, 7, 8] // 夏季
        let winterMonths = [12, 1, 2] // 冬季
        
        if summerMonths.contains(month) {
            return cocktail.tags.contains("夏日") || 
                   cocktail.tags.contains("清爽") ||
                   cocktail.category == .fruity
        } else if winterMonths.contains(month) {
            return cocktail.tags.contains("温暖") ||
                   cocktail.category == .hot ||
                   cocktail.tags.contains("冬日")
        }
        
        return false
    }
    
    private func generateNearbyStores(for ingredient: Ingredient) -> [String]? {
        // 模拟附近商店数据
        let commonStores = ["华润万家", "永辉超市", "家乐福", "沃尔玛"]
        let specialtyStores = ["酒类专卖店", "进口食品店", "高端超市"]
        
        if ingredient.isAlcoholic {
            return Array((specialtyStores + commonStores).shuffled().prefix(2))
        } else {
            return Array(commonStores.shuffled().prefix(2))
        }
    }
    
    // MARK: - Personalized Recommendations
    
    func getPersonalizedRecommendations(for user: User, limit: Int = 5) -> [Cocktail] {
        let (cocktails, inventory, _) = dataManager.getRecommendationData()
        
        // 基于用户历史制作记录推荐
        let userHistory = dataManager.makingRecords
        let madeCategories = Set(userHistory.compactMap { record in
            cocktails.first { $0.id.uuidString == record.cocktailId }?.category
        })
        
        // 推荐相似类别但未制作过的鸡尾酒
        let madeCocktailIds = Set(userHistory.map { $0.cocktailId })
        
        let recommendations = cocktails.filter { cocktail in
            !madeCocktailIds.contains(cocktail.id.uuidString) &&
            (madeCategories.contains(cocktail.category) || madeCategories.isEmpty)
        }
        
        // 按可制作性和评分排序
        let sortedRecommendations = recommendations.map { cocktail in
            cocktail.canMakeWith(inventory: inventory)
        }.sorted { match1, match2 in
            if match1.matchPercentage != match2.matchPercentage {
                return match1.matchPercentage > match2.matchPercentage
            }
            return match1.cocktail.rating > match2.cocktail.rating
        }
        
        return Array(sortedRecommendations.map { $0.cocktail }.prefix(limit))
    }
    
    // MARK: - Smart Suggestions
    
    func getSuggestionsForIngredient(_ ingredient: Ingredient) -> [Cocktail] {
        let (cocktails, _, _) = dataManager.getRecommendationData()
        
        return cocktails.filter { cocktail in
            cocktail.ingredients.contains { $0.ingredient.id == ingredient.id }
        }.sorted { $0.rating > $1.rating }
    }
    
    func getSuggestionsForCategory(_ category: CocktailCategory, limit: Int = 10) -> [Cocktail] {
        let (cocktails, inventory, _) = dataManager.getRecommendationData()
        
        let categoryCocktails = cocktails.filter { $0.category == category }
        
        return categoryCocktails.map { cocktail in
            cocktail.canMakeWith(inventory: inventory)
        }.sorted { match1, match2 in
            if match1.matchPercentage != match2.matchPercentage {
                return match1.matchPercentage > match2.matchPercentage
            }
            return match1.cocktail.rating > match2.cocktail.rating
        }.map { $0.cocktail }.prefix(limit).map { $0 }
    }
    
    func getWeeklyRecommendations() -> [Cocktail] {
        let (cocktails, inventory, user) = dataManager.getRecommendationData()
        
        // 每周推荐不同类型的鸡尾酒
        let weekOfYear = Calendar.current.component(.weekOfYear, from: Date())
        let categories = CocktailCategory.allCases
        let weeklyCategory = categories[weekOfYear % categories.count]
        
        return getSuggestionsForCategory(weeklyCategory, limit: 5)
    }
    
    // MARK: - Private Methods
    
    private func setupDataObservers() {
        // 监听库存变化
        dataManager.$inventoryItems
            .debounce(for: .seconds(1), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshRecommendations()
            }
            .store(in: &cancellables)
        
        // 监听用户偏好变化
        dataManager.$currentUser
            .debounce(for: .seconds(1), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshRecommendations()
            }
            .store(in: &cancellables)
    }
}

// MARK: - Extensions

extension RecommendationEngine {
    // 获取今日推荐
    func getTodayRecommendation() -> Cocktail? {
        guard let recommendations = currentRecommendations else { return nil }
        
        // 优先推荐可制作的
        if let available = recommendations.availableCocktails.first {
            return available.cocktail
        }
        
        // 其次推荐趋势鸡尾酒
        return recommendations.trendingCocktails.first
    }
    
    // 获取快速制作推荐（5分钟内）
    func getQuickMakeRecommendations() -> [Cocktail] {
        guard let recommendations = currentRecommendations else { return [] }
        
        return recommendations.availableCocktails
            .filter { $0.cocktail.preparationTime <= 5 }
            .map { $0.cocktail }
    }
    
    // 获取新手推荐
    func getBeginnerRecommendations() -> [Cocktail] {
        guard let recommendations = currentRecommendations else { return [] }
        
        return recommendations.availableCocktails
            .filter { $0.cocktail.difficulty == .easy }
            .map { $0.cocktail }
    }
    
    // 获取派对推荐
    func getPartyRecommendations() -> [Cocktail] {
        let (cocktails, inventory, _) = dataManager.getRecommendationData()
        
        let partyCocktails = cocktails.filter { cocktail in
            cocktail.category == .party || 
            cocktail.tags.contains("派对") ||
            cocktail.servings > 1
        }
        
        return partyCocktails.map { cocktail in
            cocktail.canMakeWith(inventory: inventory)
        }.filter { $0.matchPercentage >= 0.8 }
        .sorted { $0.matchPercentage > $1.matchPercentage }
        .map { $0.cocktail }
    }
}
