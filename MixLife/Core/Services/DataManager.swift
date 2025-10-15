//
//  DataManager.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import Foundation
import CoreData
import Combine

// MARK: - 数据管理器
class DataManager: ObservableObject {
    static let shared = DataManager()
    
    // MARK: - Core Data Stack
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "MixLife")
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Core Data error: \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    // MARK: - Published Properties
    
    @Published var cocktails: [Cocktail] = []
    @Published var ingredients: [Ingredient] = []
    @Published var inventoryItems: [InventoryItem] = []
    @Published var currentUser: User = User.sampleUser
    @Published var makingRecords: [CocktailMakingRecord] = []
    @Published var favoritesCocktails: Set<UUID> = []
    
    // MARK: - Private Properties
    
    private var cancellables = Set<AnyCancellable>()
    private let userDefaults = UserDefaults.standard
    
    // MARK: - Initialization
    
    private init() {
        loadInitialData()
        setupNotifications()
    }
    
    // MARK: - Public Methods
    
    func initialize() {
        loadUserData()
        loadCocktailData()
        loadInventoryData()
        loadFavoritesData()
        print("✅ DataManager 初始化完成")
    }
    
    func saveContext() {
        let context = persistentContainer.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
                print("✅ Core Data 保存成功")
            } catch {
                let nsError = error as NSError
                print("❌ Core Data 保存失败: \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    // MARK: - Cocktail Methods
    
    func loadCocktails() -> [Cocktail] {
        return cocktails
    }
    
    func getCocktail(by id: UUID) -> Cocktail? {
        return cocktails.first { $0.id == id }
    }
    
    func searchCocktails(query: String) -> [Cocktail] {
        if query.isEmpty {
            return cocktails
        }
        
        return cocktails.filter { cocktail in
            cocktail.name.localizedCaseInsensitiveContains(query) ||
            cocktail.nameEN.localizedCaseInsensitiveContains(query) ||
            cocktail.description.localizedCaseInsensitiveContains(query) ||
            cocktail.tags.contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }
    
    func getCocktailsByCategory(_ category: CocktailCategory) -> [Cocktail] {
        return cocktails.filter { $0.category == category }
    }
    
    func getCocktailsByDifficulty(_ difficulty: Difficulty) -> [Cocktail] {
        return cocktails.filter { $0.difficulty == difficulty }
    }
    
    // MARK: - Ingredient Methods
    
    func loadIngredients() -> [Ingredient] {
        return ingredients
    }
    
    func getIngredient(by id: UUID) -> Ingredient? {
        return ingredients.first { $0.id == id }
    }
    
    func searchIngredients(query: String) -> [Ingredient] {
        if query.isEmpty {
            return ingredients
        }
        
        return ingredients.filter { ingredient in
            ingredient.name.localizedCaseInsensitiveContains(query) ||
            ingredient.nameEN.localizedCaseInsensitiveContains(query) ||
            (ingredient.description?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }
    
    func getIngredientsByCategory(_ category: IngredientCategory) -> [Ingredient] {
        return ingredients.filter { $0.category == category }
    }
    
    // MARK: - Inventory Methods
    
    func loadInventoryItems() -> [InventoryItem] {
        return inventoryItems
    }
    
    func addInventoryItem(_ item: InventoryItem) {
        inventoryItems.append(item)
        saveInventoryData()
        
        // 更新用户统计
        currentUser.statistics.totalIngredientsPurchased += 1
        if let price = item.purchasePrice {
            currentUser.statistics.totalSpent += price
        }
        saveUserData()
        
        objectWillChange.send()
    }
    
    func updateInventoryItem(_ item: InventoryItem) {
        if let index = inventoryItems.firstIndex(where: { $0.id == item.id }) {
            inventoryItems[index] = item
            saveInventoryData()
            objectWillChange.send()
        }
    }
    
    func removeInventoryItem(_ item: InventoryItem) {
        inventoryItems.removeAll { $0.id == item.id }
        saveInventoryData()
        objectWillChange.send()
    }
    
    func getInventoryItem(for ingredient: Ingredient) -> InventoryItem? {
        return inventoryItems.first { $0.ingredient.id == ingredient.id }
    }
    
    func getInventoryStats() -> InventoryStats {
        return InventoryStats(items: inventoryItems)
    }
    
    func getExpiringItems(within days: Int = 3) -> [InventoryItem] {
        let targetDate = Calendar.current.date(byAdding: .day, value: days, to: Date()) ?? Date()
        return inventoryItems.filter { item in
            guard let expiryDate = item.expiryDate else { return false }
            return expiryDate <= targetDate && expiryDate >= Date()
        }
    }
    
    func getLowStockItems() -> [InventoryItem] {
        return inventoryItems.filter { $0.isLowStock }
    }
    
    // MARK: - User Methods
    
    func updateUser(_ user: User) {
        currentUser = user
        saveUserData()
        objectWillChange.send()
    }
    
    func updateUserPreferences(_ preferences: UserPreferences) {
        currentUser.preferences = preferences
        currentUser.updatedAt = Date()
        saveUserData()
        objectWillChange.send()
    }
    
    // MARK: - Making Records Methods
    
    func addMakingRecord(_ record: CocktailMakingRecord) {
        makingRecords.append(record)
        currentUser.recordCocktailMade(record)
        
        // 检查并解锁成就
        checkAndUnlockAchievements()
        
        saveMakingRecords()
        saveUserData()
        objectWillChange.send()
    }
    
    func getMakingRecords(for cocktailId: String) -> [CocktailMakingRecord] {
        return makingRecords.filter { $0.cocktailId == cocktailId }
    }
    
    func getRecentMakingRecords(limit: Int = 10) -> [CocktailMakingRecord] {
        return Array(makingRecords.sorted { $0.madeAt > $1.madeAt }.prefix(limit))
    }
    
    // MARK: - Favorites Methods
    
    func addToFavorites(_ cocktailId: UUID) {
        favoritesCocktails.insert(cocktailId)
        saveFavoritesData()
        objectWillChange.send()
    }
    
    func removeFromFavorites(_ cocktailId: UUID) {
        favoritesCocktails.remove(cocktailId)
        saveFavoritesData()
        objectWillChange.send()
    }
    
    func isFavorite(_ cocktailId: UUID) -> Bool {
        return favoritesCocktails.contains(cocktailId)
    }
    
    func getFavoriteCocktails() -> [Cocktail] {
        return cocktails.filter { favoritesCocktails.contains($0.id) }
    }
    
    // MARK: - Achievement Methods
    
    func checkAndUnlockAchievements() {
        let stats = currentUser.statistics
        var updatedAchievements = currentUser.achievements
        
        // 检查各种成就条件
        for achievement in Achievement.predefinedAchievements {
            if let index = updatedAchievements.firstIndex(where: { $0.id == achievement.id }) {
                // 更新现有成就进度
                let currentProgress = calculateAchievementProgress(achievement, stats: stats)
                updatedAchievements[index].progress = currentProgress
            } else {
                // 添加新成就
                var newAchievement = achievement
                newAchievement.progress = calculateAchievementProgress(achievement, stats: stats)
                updatedAchievements.append(newAchievement)
            }
        }
        
        currentUser.achievements = updatedAchievements
    }
    
    private func calculateAchievementProgress(_ achievement: Achievement, stats: UserStatistics) -> Int {
        switch achievement.title {
        case "初次尝试", "调酒新手", "入门完成":
            return stats.totalCocktailsMade
        case "材料收集家", "库存大师":
            return inventoryItems.count
        case "完美主义者":
            return stats.perfectRatings
        case "每日调酒":
            return stats.consecutiveDays
        case "月度达人":
            return stats.cocktailsMadeThisMonth
        case "年度大师":
            return stats.totalCocktailsMade // 简化实现
        default:
            return 0
        }
    }
    
    // MARK: - Private Methods
    
    private func loadInitialData() {
        // 加载示例数据
        cocktails = Cocktail.sampleData
        ingredients = Ingredient.sampleIngredients
        inventoryItems = InventoryItem.sampleData
        
        // 初始化用户成就
        currentUser.achievements = Achievement.predefinedAchievements
    }
    
    private func setupNotifications() {
        // 监听应用生命周期
        NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)
            .sink { [weak self] _ in
                self?.saveContext()
            }
            .store(in: &cancellables)
        
        NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)
            .sink { [weak self] _ in
                self?.saveContext()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Persistence
    
    private func loadUserData() {
        if let data = userDefaults.data(forKey: "CurrentUser"),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            currentUser = user
        }
    }
    
    private func saveUserData() {
        if let data = try? JSONEncoder().encode(currentUser) {
            userDefaults.set(data, forKey: "CurrentUser")
        }
    }
    
    private func loadCocktailData() {
        // 在实际应用中，这里会从Core Data或网络加载数据
        // 目前使用示例数据
    }
    
    private func loadInventoryData() {
        if let data = userDefaults.data(forKey: "InventoryItems"),
           let items = try? JSONDecoder().decode([InventoryItem].self, from: data) {
            inventoryItems = items
        }
    }
    
    private func saveInventoryData() {
        if let data = try? JSONEncoder().encode(inventoryItems) {
            userDefaults.set(data, forKey: "InventoryItems")
        }
    }
    
    private func loadFavoritesData() {
        if let data = userDefaults.data(forKey: "FavoritesCocktails"),
           let favorites = try? JSONDecoder().decode(Set<UUID>.self, from: data) {
            favoritesCocktails = favorites
        }
    }
    
    private func saveFavoritesData() {
        if let data = try? JSONEncoder().encode(favoritesCocktails) {
            userDefaults.set(data, forKey: "FavoritesCocktails")
        }
    }
    
    private func saveMakingRecords() {
        if let data = try? JSONEncoder().encode(makingRecords) {
            userDefaults.set(data, forKey: "MakingRecords")
        }
    }
    
    private func loadMakingRecords() {
        if let data = userDefaults.data(forKey: "MakingRecords"),
           let records = try? JSONDecoder().decode([CocktailMakingRecord].self, from: data) {
            makingRecords = records
        }
    }
}

// MARK: - Extensions

extension DataManager {
    // 获取推荐数据（供RecommendationEngine使用）
    func getRecommendationData() -> (cocktails: [Cocktail], inventory: [InventoryItem], user: User) {
        return (cocktails, inventoryItems, currentUser)
    }
    
    // 批量操作
    func performBatchUpdate(_ updates: @escaping () -> Void) {
        updates()
        objectWillChange.send()
    }
    
    // 数据导出（用于备份）
    func exportUserData() -> [String: Any] {
        return [
            "user": try? JSONEncoder().encode(currentUser),
            "inventory": try? JSONEncoder().encode(inventoryItems),
            "favorites": try? JSONEncoder().encode(favoritesCocktails),
            "records": try? JSONEncoder().encode(makingRecords)
        ]
    }
    
    // 数据导入（用于恢复）
    func importUserData(_ data: [String: Any]) {
        if let userData = data["user"] as? Data,
           let user = try? JSONDecoder().decode(User.self, from: userData) {
            currentUser = user
        }
        
        if let inventoryData = data["inventory"] as? Data,
           let inventory = try? JSONDecoder().decode([InventoryItem].self, from: inventoryData) {
            inventoryItems = inventory
        }
        
        if let favoritesData = data["favorites"] as? Data,
           let favorites = try? JSONDecoder().decode(Set<UUID>.self, from: favoritesData) {
            favoritesCocktails = favorites
        }
        
        if let recordsData = data["records"] as? Data,
           let records = try? JSONDecoder().decode([CocktailMakingRecord].self, from: recordsData) {
            makingRecords = records
        }
        
        // 保存所有数据
        saveUserData()
        saveInventoryData()
        saveFavoritesData()
        saveMakingRecords()
        
        objectWillChange.send()
    }
}
