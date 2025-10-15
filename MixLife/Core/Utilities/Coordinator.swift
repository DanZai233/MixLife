//
//  Coordinator.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import UIKit

// MARK: - Coordinator Protocol
protocol Coordinator: AnyObject {
    var childCoordinators: [Coordinator] { get set }
    var navigationController: UINavigationController { get set }
    
    func start()
    func childDidFinish(_ child: Coordinator?)
}

extension Coordinator {
    func childDidFinish(_ child: Coordinator?) {
        for (index, coordinator) in childCoordinators.enumerated() {
            if coordinator === child {
                childCoordinators.remove(at: index)
                break
            }
        }
    }
}

// MARK: - Main Coordinator
class MainCoordinator: Coordinator {
    var childCoordinators = [Coordinator]()
    var navigationController = UINavigationController()
    var window: UIWindow?
    
    func start() {
        // 创建主TabBar控制器
        let tabBarController = MainTabBarController()
        
        // 设置各个Tab的协调器
        setupTabCoordinators(for: tabBarController)
        
        // 设置窗口
        window?.rootViewController = tabBarController
        
        print("🚀 MainCoordinator 启动完成")
    }
    
    private func setupTabCoordinators(for tabBarController: MainTabBarController) {
        // 发现页面
        let discoverNav = UINavigationController()
        let discoverCoordinator = DiscoverCoordinator(navigationController: discoverNav)
        discoverCoordinator.start()
        childCoordinators.append(discoverCoordinator)
        
        // 库存页面
        let inventoryNav = UINavigationController()
        let inventoryCoordinator = InventoryCoordinator(navigationController: inventoryNav)
        inventoryCoordinator.start()
        childCoordinators.append(inventoryCoordinator)
        
        // 推荐页面
        let recommendationsNav = UINavigationController()
        let recommendationsCoordinator = RecommendationsCoordinator(navigationController: recommendationsNav)
        recommendationsCoordinator.start()
        childCoordinators.append(recommendationsCoordinator)
        
        // 收藏页面
        let favoritesNav = UINavigationController()
        let favoritesCoordinator = FavoritesCoordinator(navigationController: favoritesNav)
        favoritesCoordinator.start()
        childCoordinators.append(favoritesCoordinator)
        
        // 个人中心
        let profileNav = UINavigationController()
        let profileCoordinator = ProfileCoordinator(navigationController: profileNav)
        profileCoordinator.start()
        childCoordinators.append(profileCoordinator)
        
        // 设置TabBar的视图控制器
        tabBarController.viewControllers = [
            discoverNav,
            inventoryNav,
            recommendationsNav,
            favoritesNav,
            profileNav
        ]
    }
}

// MARK: - Discover Coordinator
class DiscoverCoordinator: Coordinator {
    var childCoordinators = [Coordinator]()
    var navigationController: UINavigationController
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        let discoverVC = DiscoverViewController()
        discoverVC.coordinator = self
        navigationController.pushViewController(discoverVC, animated: false)
    }
    
    func showCocktailDetail(_ cocktail: Cocktail) {
        let detailVC = CocktailDetailViewController(cocktail: cocktail)
        detailVC.coordinator = self
        navigationController.pushViewController(detailVC, animated: true)
    }
    
    func showSearch() {
        let searchVC = SearchViewController()
        searchVC.coordinator = self
        navigationController.pushViewController(searchVC, animated: true)
    }
}

// MARK: - Inventory Coordinator
class InventoryCoordinator: Coordinator {
    var childCoordinators = [Coordinator]()
    var navigationController: UINavigationController
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        let inventoryVC = InventoryViewController()
        inventoryVC.coordinator = self
        navigationController.pushViewController(inventoryVC, animated: false)
    }
    
    func showAddIngredient() {
        let addVC = AddIngredientViewController()
        addVC.coordinator = self
        let navController = UINavigationController(rootViewController: addVC)
        navigationController.present(navController, animated: true)
    }
    
    func showIngredientDetail(_ item: InventoryItem) {
        let detailVC = IngredientDetailViewController(item: item)
        detailVC.coordinator = self
        navigationController.pushViewController(detailVC, animated: true)
    }
}

// MARK: - Recommendations Coordinator
class RecommendationsCoordinator: Coordinator {
    var childCoordinators = [Coordinator]()
    var navigationController: UINavigationController
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        let recommendationsVC = RecommendationsViewController()
        recommendationsVC.coordinator = self
        navigationController.pushViewController(recommendationsVC, animated: false)
    }
    
    func showCocktailDetail(_ cocktail: Cocktail) {
        let detailVC = CocktailDetailViewController(cocktail: cocktail)
        detailVC.coordinator = self
        navigationController.pushViewController(detailVC, animated: true)
    }
    
    func showShoppingList() {
        let shoppingVC = ShoppingListViewController()
        shoppingVC.coordinator = self
        navigationController.pushViewController(shoppingVC, animated: true)
    }
}

// MARK: - Favorites Coordinator
class FavoritesCoordinator: Coordinator {
    var childCoordinators = [Coordinator]()
    var navigationController: UINavigationController
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        let favoritesVC = FavoritesViewController()
        favoritesVC.coordinator = self
        navigationController.pushViewController(favoritesVC, animated: false)
    }
    
    func showCocktailDetail(_ cocktail: Cocktail) {
        let detailVC = CocktailDetailViewController(cocktail: cocktail)
        detailVC.coordinator = self
        navigationController.pushViewController(detailVC, animated: true)
    }
    
    func showMakingHistory() {
        let historyVC = MakingHistoryViewController()
        historyVC.coordinator = self
        navigationController.pushViewController(historyVC, animated: true)
    }
}

// MARK: - Profile Coordinator
class ProfileCoordinator: Coordinator {
    var childCoordinators = [Coordinator]()
    var navigationController: UINavigationController
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        let profileVC = ProfileViewController()
        profileVC.coordinator = self
        navigationController.pushViewController(profileVC, animated: false)
    }
    
    func showSettings() {
        let settingsVC = SettingsViewController()
        settingsVC.coordinator = self
        navigationController.pushViewController(settingsVC, animated: true)
    }
    
    func showAchievements() {
        let achievementsVC = AchievementsViewController()
        achievementsVC.coordinator = self
        navigationController.pushViewController(achievementsVC, animated: true)
    }
    
    func showStatistics() {
        let statsVC = StatisticsViewController()
        statsVC.coordinator = self
        navigationController.pushViewController(statsVC, animated: true)
    }
}
