//
//  SceneDelegate.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    var mainCoordinator: MainCoordinator?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        // 创建主窗口
        window = UIWindow(windowScene: windowScene)
        
        // 初始化主协调器
        mainCoordinator = MainCoordinator()
        mainCoordinator?.window = window
        
        // 启动应用
        mainCoordinator?.start()
        
        // 显示窗口
        window?.makeKeyAndVisible()
        
        print("🚀 MixLife 应用启动成功")
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
        
        // 刷新推荐数据
        RecommendationEngine.shared.refreshRecommendations()
        
        // 检查库存状态
        InventoryManager.shared.checkExpiringItems()
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
        
        // 保存用户数据
        DataManager.shared.saveContext()
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
        
        // 保存Core Data上下文
        DataManager.shared.saveContext()
    }
}
