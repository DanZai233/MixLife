//
//  NotificationService.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import Foundation
import UserNotifications
import UIKit

// MARK: - 通知服务
class NotificationService: NSObject, ObservableObject {
    static let shared = NotificationService()
    
    // MARK: - Published Properties
    
    @Published var isAuthorized = false
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    
    // MARK: - Private Properties
    
    private let center = UNUserNotificationCenter.current()
    
    // MARK: - Initialization
    
    override init() {
        super.init()
        center.delegate = self
        checkAuthorizationStatus()
    }
    
    // MARK: - Public Methods
    
    func requestPermission() {
        center.requestAuthorization(options: [.alert, .badge, .sound]) { [weak self] granted, error in
            DispatchQueue.main.async {
                self?.isAuthorized = granted
                if granted {
                    self?.setupNotificationCategories()
                    print("✅ 通知权限已获取")
                } else {
                    print("❌ 通知权限被拒绝")
                }
            }
            
            if let error = error {
                print("❌ 通知权限请求错误: \(error)")
            }
        }
    }
    
    func checkAuthorizationStatus() {
        center.getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.authorizationStatus = settings.authorizationStatus
                self?.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func scheduleNotification(_ request: UNNotificationRequest) {
        guard isAuthorized else {
            print("❌ 无通知权限，无法发送通知")
            return
        }
        
        center.add(request) { error in
            if let error = error {
                print("❌ 通知调度失败: \(error)")
            } else {
                print("✅ 通知已调度: \(request.identifier)")
            }
        }
    }
    
    func cancelNotification(withIdentifier identifier: String) {
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        print("🗑️ 已取消通知: \(identifier)")
    }
    
    func cancelAllNotifications() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
        print("🗑️ 已取消所有通知")
    }
    
    // MARK: - Specific Notifications
    
    func scheduleExpiryReminder(for item: InventoryItem) {
        guard let expiryDate = item.expiryDate else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "材料即将过期"
        content.body = "\(item.ingredient.name) 将在今天过期，请尽快使用"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "EXPIRY_REMINDER"
        content.userInfo = [
            "type": "expiry",
            "itemId": item.id.uuidString,
            "ingredientName": item.ingredient.name
        ]
        
        // 在过期日期的早上9点提醒
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: expiryDate)
        components.hour = 9
        components.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "expiry_\(item.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        scheduleNotification(request)
    }
    
    func scheduleLowStockReminder(for item: InventoryItem) {
        let content = UNMutableNotificationContent()
        content.title = "库存不足"
        content.body = "\(item.ingredient.name) 库存不足，建议及时补充"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "LOW_STOCK_REMINDER"
        content.userInfo = [
            "type": "lowStock",
            "itemId": item.id.uuidString,
            "ingredientName": item.ingredient.name
        ]
        
        // 延迟2小时发送，避免频繁通知
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 7200, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "lowstock_\(item.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        scheduleNotification(request)
    }
    
    func scheduleDailyRecommendation() {
        let content = UNMutableNotificationContent()
        content.title = "今日推荐"
        content.body = "看看今天可以制作什么鸡尾酒吧！"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "DAILY_RECOMMENDATION"
        content.userInfo = ["type": "dailyRecommendation"]
        
        // 每天晚上7点推送
        var components = DateComponents()
        components.hour = 19
        components.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "daily_recommendation",
            content: content,
            trigger: trigger
        )
        
        scheduleNotification(request)
    }
    
    func scheduleWeeklyReview() {
        let content = UNMutableNotificationContent()
        content.title = "本周回顾"
        content.body = "查看你本周的调酒成就和统计数据"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "WEEKLY_REVIEW"
        content.userInfo = ["type": "weeklyReview"]
        
        // 每周日晚上8点推送
        var components = DateComponents()
        components.weekday = 1 // 周日
        components.hour = 20
        components.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "weekly_review",
            content: content,
            trigger: trigger
        )
        
        scheduleNotification(request)
    }
    
    func scheduleAchievementUnlocked(_ achievement: Achievement) {
        let content = UNMutableNotificationContent()
        content.title = "🏆 成就解锁！"
        content.body = "恭喜解锁成就：\(achievement.title)"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "ACHIEVEMENT_UNLOCKED"
        content.userInfo = [
            "type": "achievement",
            "achievementId": achievement.id.uuidString,
            "achievementTitle": achievement.title
        ]
        
        // 立即发送
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "achievement_\(achievement.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        scheduleNotification(request)
    }
    
    func scheduleShoppingReminder(items: [ShoppingItem]) {
        guard !items.isEmpty else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "购物提醒"
        
        if items.count == 1 {
            content.body = "别忘了购买 \(items[0].ingredient.name)，可以解锁 \(items[0].unlocksCocktails.count) 款鸡尾酒"
        } else {
            content.body = "你有 \(items.count) 种材料需要购买，快去看看购物清单吧"
        }
        
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "SHOPPING_REMINDER"
        content.userInfo = [
            "type": "shopping",
            "itemCount": items.count
        ]
        
        // 明天上午10点提醒
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        var components = Calendar.current.dateComponents([.year, .month, .day], from: tomorrow)
        components.hour = 10
        components.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "shopping_reminder",
            content: content,
            trigger: trigger
        )
        
        scheduleNotification(request)
    }
    
    // MARK: - Private Methods
    
    private func setupNotificationCategories() {
        let expiryCategory = UNNotificationCategory(
            identifier: "EXPIRY_REMINDER",
            actions: [
                UNNotificationAction(
                    identifier: "VIEW_ITEM",
                    title: "查看详情",
                    options: [.foreground]
                ),
                UNNotificationAction(
                    identifier: "MARK_USED",
                    title: "标记已用完",
                    options: []
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        let lowStockCategory = UNNotificationCategory(
            identifier: "LOW_STOCK_REMINDER",
            actions: [
                UNNotificationAction(
                    identifier: "ADD_TO_SHOPPING_LIST",
                    title: "加入购物清单",
                    options: []
                ),
                UNNotificationAction(
                    identifier: "VIEW_INVENTORY",
                    title: "查看库存",
                    options: [.foreground]
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        let recommendationCategory = UNNotificationCategory(
            identifier: "DAILY_RECOMMENDATION",
            actions: [
                UNNotificationAction(
                    identifier: "VIEW_RECOMMENDATIONS",
                    title: "查看推荐",
                    options: [.foreground]
                ),
                UNNotificationAction(
                    identifier: "DISMISS",
                    title: "稍后查看",
                    options: []
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        let achievementCategory = UNNotificationCategory(
            identifier: "ACHIEVEMENT_UNLOCKED",
            actions: [
                UNNotificationAction(
                    identifier: "VIEW_ACHIEVEMENTS",
                    title: "查看成就",
                    options: [.foreground]
                ),
                UNNotificationAction(
                    identifier: "SHARE_ACHIEVEMENT",
                    title: "分享成就",
                    options: []
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        let shoppingCategory = UNNotificationCategory(
            identifier: "SHOPPING_REMINDER",
            actions: [
                UNNotificationAction(
                    identifier: "VIEW_SHOPPING_LIST",
                    title: "查看购物清单",
                    options: [.foreground]
                ),
                UNNotificationAction(
                    identifier: "SNOOZE_REMINDER",
                    title: "稍后提醒",
                    options: []
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        center.setNotificationCategories([
            expiryCategory,
            lowStockCategory,
            recommendationCategory,
            achievementCategory,
            shoppingCategory
        ])
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension NotificationService: UNUserNotificationCenterDelegate {
    // 应用在前台时收到通知
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        // 在前台显示通知
        completionHandler([.banner, .sound, .badge])
    }
    
    // 用户点击通知
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        
        let userInfo = response.notification.request.content.userInfo
        let actionIdentifier = response.actionIdentifier
        
        handleNotificationAction(actionIdentifier: actionIdentifier, userInfo: userInfo)
        
        completionHandler()
    }
    
    private func handleNotificationAction(actionIdentifier: String, userInfo: [AnyHashable: Any]) {
        guard let type = userInfo["type"] as? String else { return }
        
        switch actionIdentifier {
        case "VIEW_ITEM", "VIEW_INVENTORY":
            // 导航到库存页面
            NotificationCenter.default.post(name: .navigateToInventory, object: nil)
            
        case "VIEW_RECOMMENDATIONS":
            // 导航到推荐页面
            NotificationCenter.default.post(name: .navigateToRecommendations, object: nil)
            
        case "VIEW_ACHIEVEMENTS":
            // 导航到成就页面
            NotificationCenter.default.post(name: .navigateToProfile, object: nil)
            
        case "VIEW_SHOPPING_LIST":
            // 导航到购物清单
            NotificationCenter.default.post(name: .navigateToShoppingList, object: nil)
            
        case "ADD_TO_SHOPPING_LIST":
            if let itemId = userInfo["itemId"] as? String {
                // 添加到购物清单的逻辑
                print("添加到购物清单: \(itemId)")
            }
            
        case "MARK_USED":
            if let itemId = userInfo["itemId"] as? String {
                // 标记为已用完的逻辑
                print("标记已用完: \(itemId)")
            }
            
        case "SHARE_ACHIEVEMENT":
            if let achievementTitle = userInfo["achievementTitle"] as? String {
                // 分享成就的逻辑
                shareAchievement(title: achievementTitle)
            }
            
        case "SNOOZE_REMINDER":
            // 延后提醒
            scheduleSnoozeReminder(type: type, userInfo: userInfo)
            
        default:
            break
        }
    }
    
    private func shareAchievement(title: String) {
        let text = "我在 MixLife 中解锁了新成就：\(title) 🏆"
        
        DispatchQueue.main.async {
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let window = windowScene.windows.first,
                  let rootViewController = window.rootViewController else { return }
            
            let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
            rootViewController.present(activityVC, animated: true)
        }
    }
    
    private func scheduleSnoozeReminder(type: String, userInfo: [AnyHashable: Any]) {
        let content = UNMutableNotificationContent()
        content.title = "提醒"
        content.body = "你之前设置的提醒"
        content.sound = .default
        content.userInfo = userInfo
        
        // 1小时后再次提醒
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3600, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "snooze_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        scheduleNotification(request)
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let navigateToInventory = Notification.Name("navigateToInventory")
    static let navigateToRecommendations = Notification.Name("navigateToRecommendations")
    static let navigateToProfile = Notification.Name("navigateToProfile")
    static let navigateToShoppingList = Notification.Name("navigateToShoppingList")
}

// MARK: - Extensions

extension NotificationService {
    // 获取待发送的通知数量
    func getPendingNotificationCount(completion: @escaping (Int) -> Void) {
        center.getPendingNotificationRequests { requests in
            completion(requests.count)
        }
    }
    
    // 获取已发送的通知数量
    func getDeliveredNotificationCount(completion: @escaping (Int) -> Void) {
        center.getDeliveredNotifications { notifications in
            completion(notifications.count)
        }
    }
    
    // 清理过期的通知
    func cleanupExpiredNotifications() {
        center.getPendingNotificationRequests { requests in
            let now = Date()
            let expiredIdentifiers = requests.compactMap { request -> String? in
                if let trigger = request.trigger as? UNCalendarNotificationTrigger,
                   let nextTriggerDate = trigger.nextTriggerDate(),
                   nextTriggerDate < now {
                    return request.identifier
                }
                return nil
            }
            
            if !expiredIdentifiers.isEmpty {
                self.center.removePendingNotificationRequests(withIdentifiers: expiredIdentifiers)
                print("🗑️ 已清理 \(expiredIdentifiers.count) 个过期通知")
            }
        }
    }
}
