//
//  InventoryManager.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import Foundation
import Combine
import UserNotifications

// MARK: - 库存管理器
class InventoryManager: ObservableObject {
    static let shared = InventoryManager()
    
    // MARK: - Published Properties
    
    @Published var expiringItems: [InventoryItem] = []
    @Published var lowStockItems: [InventoryItem] = []
    @Published var outOfStockItems: [InventoryItem] = []
    @Published var lastCheckDate: Date = Date()
    
    // MARK: - Private Properties
    
    private var cancellables = Set<AnyCancellable>()
    private let dataManager = DataManager.shared
    private let notificationService = NotificationService.shared
    
    // MARK: - Initialization
    
    private init() {
        setupInventoryObserver()
        checkExpiringItems()
    }
    
    // MARK: - Public Methods
    
    func checkExpiringItems() {
        let items = dataManager.loadInventoryItems()
        
        // 更新各种状态的物品
        expiringItems = items.filter { $0.isExpiringSoon }
        lowStockItems = items.filter { $0.isLowStock && !$0.isExpired }
        outOfStockItems = items.filter { $0.quantity <= 0 }
        
        lastCheckDate = Date()
        
        // 发送通知
        scheduleExpiryNotifications()
        scheduleLowStockNotifications()
        
        print("📦 库存检查完成: 即将过期 \(expiringItems.count) 项, 库存不足 \(lowStockItems.count) 项")
    }
    
    func consumeIngredient(_ ingredient: Ingredient, amount: Double, unit: MeasurementUnit) -> Bool {
        guard var item = dataManager.getInventoryItem(for: ingredient) else {
            print("❌ 未找到库存项目: \(ingredient.name)")
            return false
        }
        
        // 转换单位（如果需要）
        let consumeAmount = convertToItemUnit(amount: amount, from: unit, to: item.unit)
        
        if item.consume(amount: consumeAmount) {
            dataManager.updateInventoryItem(item)
            
            // 检查是否需要补货提醒
            if item.isLowStock {
                scheduleRestockNotification(for: item)
            }
            
            print("✅ 消耗材料: \(ingredient.name) \(amount)\(unit.abbreviation)")
            return true
        } else {
            print("❌ 库存不足: \(ingredient.name)")
            return false
        }
    }
    
    func addIngredient(_ ingredient: Ingredient, amount: Double, unit: MeasurementUnit, expiryDate: Date? = nil, purchasePrice: Double? = nil, brand: String? = nil) {
        if let existingItem = dataManager.getInventoryItem(for: ingredient) {
            // 更新现有库存
            var updatedItem = existingItem
            let addAmount = convertToItemUnit(amount: amount, from: unit, to: existingItem.unit)
            updatedItem.add(amount: addAmount)
            
            // 更新过期日期（取较近的日期）
            if let newExpiryDate = expiryDate {
                if let currentExpiry = updatedItem.expiryDate {
                    updatedItem.expiryDate = min(currentExpiry, newExpiryDate)
                } else {
                    updatedItem.expiryDate = newExpiryDate
                }
            }
            
            dataManager.updateInventoryItem(updatedItem)
        } else {
            // 创建新库存项目
            let newItem = InventoryItem(
                ingredient: ingredient,
                quantity: amount,
                unit: unit,
                expiryDate: expiryDate,
                purchasePrice: purchasePrice,
                brand: brand
            )
            dataManager.addInventoryItem(newItem)
        }
        
        print("✅ 添加库存: \(ingredient.name) \(amount)\(unit.abbreviation)")
    }
    
    func getShoppingList() -> [ShoppingItem] {
        let recommendations = RecommendationEngine.shared.currentRecommendations
        return recommendations?.shoppingList ?? []
    }
    
    func generateShoppingListText() -> String {
        let shoppingList = getShoppingList()
        let lowStock = lowStockItems
        let outOfStock = outOfStockItems
        
        var text = "🛒 MixLife 购物清单\n\n"
        
        if !outOfStock.isEmpty {
            text += "🔴 缺货项目:\n"
            for item in outOfStock {
                text += "• \(item.ingredient.name)\n"
            }
            text += "\n"
        }
        
        if !lowStock.isEmpty {
            text += "⚠️ 库存不足:\n"
            for item in lowStock {
                text += "• \(item.ingredient.name) (剩余: \(item.quantityText))\n"
            }
            text += "\n"
        }
        
        if !shoppingList.isEmpty {
            text += "💡 推荐购买:\n"
            for item in shoppingList.prefix(5) {
                text += "• \(item.ingredient.name)"
                if let price = item.estimatedPrice {
                    text += " (约¥\(Int(price)))"
                }
                text += " - 可解锁\(item.unlocksCocktails.count)款鸡尾酒\n"
            }
        }
        
        text += "\n📱 由 MixLife 生成"
        return text
    }
    
    // MARK: - Inventory Analytics
    
    func getInventoryValue() -> Double {
        return dataManager.loadInventoryItems()
            .compactMap { $0.purchasePrice }
            .reduce(0, +)
    }
    
    func getInventoryByCategory() -> [IngredientCategory: [InventoryItem]] {
        let items = dataManager.loadInventoryItems()
        return Dictionary(grouping: items) { $0.ingredient.category }
    }
    
    func getInventoryByLocation() -> [StorageLocation: [InventoryItem]] {
        let items = dataManager.loadInventoryItems()
        return Dictionary(grouping: items) { $0.location ?? .pantry }
    }
    
    func getExpiryCalendar() -> [Date: [InventoryItem]] {
        let items = dataManager.loadInventoryItems()
            .filter { $0.expiryDate != nil }
        
        return Dictionary(grouping: items) { item in
            Calendar.current.startOfDay(for: item.expiryDate!)
        }
    }
    
    func getMostUsedIngredients(limit: Int = 10) -> [Ingredient] {
        // 基于制作记录统计最常用的材料
        let records = dataManager.makingRecords
        var ingredientCounts: [String: Int] = [:]
        
        for record in records {
            for ingredientId in record.ingredientsUsed {
                ingredientCounts[ingredientId, default: 0] += 1
            }
        }
        
        let sortedIngredients = ingredientCounts.sorted { $0.value > $1.value }
        let ingredients = dataManager.loadIngredients()
        
        return sortedIngredients.compactMap { (id, _) in
            ingredients.first { $0.id.uuidString == id }
        }.prefix(limit).map { $0 }
    }
    
    // MARK: - Notifications
    
    private func scheduleExpiryNotifications() {
        guard dataManager.currentUser.preferences.enableInventoryReminders else { return }
        
        for item in expiringItems {
            guard let expiryDate = item.expiryDate else { continue }
            
            let content = UNMutableNotificationContent()
            content.title = "材料即将过期"
            content.body = "\(item.ingredient.name) 将在 \(formatExpiryDate(expiryDate)) 过期"
            content.sound = .default
            content.categoryIdentifier = "EXPIRY_REMINDER"
            
            let calendar = Calendar.current
            let components = calendar.dateComponents([.year, .month, .day, .hour], from: expiryDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            
            let request = UNNotificationRequest(
                identifier: "expiry_\(item.id.uuidString)",
                content: content,
                trigger: trigger
            )
            
            notificationService.scheduleNotification(request)
        }
    }
    
    private func scheduleLowStockNotifications() {
        guard dataManager.currentUser.preferences.enableInventoryReminders else { return }
        
        for item in lowStockItems {
            let content = UNMutableNotificationContent()
            content.title = "库存不足提醒"
            content.body = "\(item.ingredient.name) 库存不足，剩余 \(item.quantityText)"
            content.sound = .default
            content.categoryIdentifier = "LOW_STOCK_REMINDER"
            
            // 延迟1小时发送，避免频繁通知
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3600, repeats: false)
            
            let request = UNNotificationRequest(
                identifier: "lowstock_\(item.id.uuidString)",
                content: content,
                trigger: trigger
            )
            
            notificationService.scheduleNotification(request)
        }
    }
    
    private func scheduleRestockNotification(for item: InventoryItem) {
        let content = UNMutableNotificationContent()
        content.title = "建议补货"
        content.body = "\(item.ingredient.name) 库存已不足，建议及时补充"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 60, repeats: false)
        let request = UNNotificationRequest(
            identifier: "restock_\(item.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        notificationService.scheduleNotification(request)
    }
    
    // MARK: - Helper Methods
    
    private func convertToItemUnit(amount: Double, from: MeasurementUnit, to: MeasurementUnit) -> Double {
        // 简化的单位转换，实际应用中需要更完善的转换逻辑
        if from == to {
            return amount
        }
        
        // 转换为毫升作为基准
        guard let fromML = from.toMilliliters, let toML = to.toMilliliters else {
            return amount // 无法转换的单位，直接返回
        }
        
        return amount * fromML / toML
    }
    
    private func formatExpiryDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        let calendar = Calendar.current
        let now = Date()
        
        if calendar.isDate(date, inSameDayAs: now) {
            return "今天"
        } else if calendar.isDate(date, equalTo: calendar.date(byAdding: .day, value: 1, to: now)!, toGranularity: .day) {
            return "明天"
        } else {
            let days = calendar.dateComponents([.day], from: now, to: date).day ?? 0
            return "\(days)天后"
        }
    }
    
    private func setupInventoryObserver() {
        dataManager.$inventoryItems
            .sink { [weak self] _ in
                self?.checkExpiringItems()
            }
            .store(in: &cancellables)
    }
}

// MARK: - Extensions

extension InventoryManager {
    // 批量操作
    func batchUpdateInventory(_ updates: [(InventoryItem, Double)]) {
        for (item, newQuantity) in updates {
            var updatedItem = item
            updatedItem.updateQuantity(newQuantity)
            dataManager.updateInventoryItem(updatedItem)
        }
        checkExpiringItems()
    }
    
    // 清理过期物品
    func removeExpiredItems() {
        let expiredItems = dataManager.loadInventoryItems().filter { $0.isExpired }
        for item in expiredItems {
            dataManager.removeInventoryItem(item)
        }
        print("🗑️ 已清理 \(expiredItems.count) 个过期物品")
    }
    
    // 库存预警设置
    func updateLowStockThreshold(_ threshold: Double) {
        var preferences = dataManager.currentUser.preferences
        preferences.lowStockThreshold = threshold
        dataManager.updateUserPreferences(preferences)
        checkExpiringItems()
    }
    
    // 获取库存报告
    func generateInventoryReport() -> InventoryReport {
        let items = dataManager.loadInventoryItems()
        let stats = dataManager.getInventoryStats()
        
        return InventoryReport(
            totalItems: stats.totalItems,
            totalValue: getInventoryValue(),
            categoryBreakdown: stats.categoryCounts,
            statusBreakdown: [
                .adequate: stats.adequateStock,
                .low: stats.lowStock,
                .outOfStock: stats.outOfStock,
                .expiringSoon: stats.expiringSoon,
                .expired: stats.expired
            ],
            mostUsedIngredients: getMostUsedIngredients(limit: 5),
            upcomingExpirations: expiringItems,
            recommendedPurchases: getShoppingList()
        )
    }
}

// MARK: - Inventory Report Model

struct InventoryReport {
    let totalItems: Int
    let totalValue: Double
    let categoryBreakdown: [IngredientCategory: Int]
    let statusBreakdown: [InventoryItem.StockStatus: Int]
    let mostUsedIngredients: [Ingredient]
    let upcomingExpirations: [InventoryItem]
    let recommendedPurchases: [ShoppingItem]
    
    var summaryText: String {
        return """
        📊 库存报告
        
        总计: \(totalItems) 种材料
        总价值: ¥\(String(format: "%.2f", totalValue))
        
        状态分布:
        • 充足: \(statusBreakdown[.adequate] ?? 0) 种
        • 不足: \(statusBreakdown[.low] ?? 0) 种  
        • 缺货: \(statusBreakdown[.outOfStock] ?? 0) 种
        • 即将过期: \(statusBreakdown[.expiringSoon] ?? 0) 种
        
        建议购买: \(recommendedPurchases.count) 种材料
        """
    }
}
