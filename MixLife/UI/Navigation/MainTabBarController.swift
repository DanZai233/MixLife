//
//  MainTabBarController.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import UIKit

class MainTabBarController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
        setupTabBarItems()
    }
    
    private func setupTabBar() {
        // 设置TabBar外观
        tabBar.backgroundColor = UIColor.systemBackground
        tabBar.tintColor = UIColor(named: "PrimaryColor") ?? UIColor.systemPink
        tabBar.unselectedItemTintColor = UIColor.systemGray
        
        // 设置TabBar阴影
        tabBar.layer.shadowColor = UIColor.black.cgColor
        tabBar.layer.shadowOpacity = 0.1
        tabBar.layer.shadowOffset = CGSize(width: 0, height: -2)
        tabBar.layer.shadowRadius = 4
        
        // 设置选中指示器
        tabBar.selectionIndicatorImage = createSelectionIndicator()
    }
    
    private func setupTabBarItems() {
        guard let items = tabBar.items else { return }
        
        let tabBarData: [(title: String, image: String, selectedImage: String)] = [
            ("发现", "magnifyingglass", "magnifyingglass"),
            ("库存", "archivebox", "archivebox.fill"),
            ("推荐", "star", "star.fill"),
            ("收藏", "heart", "heart.fill"),
            ("我的", "person", "person.fill")
        ]
        
        for (index, item) in items.enumerated() {
            if index < tabBarData.count {
                let data = tabBarData[index]
                item.title = data.title
                item.image = UIImage(systemName: data.image)
                item.selectedImage = UIImage(systemName: data.selectedImage)
                
                // 设置字体
                item.setTitleTextAttributes([
                    .font: UIFont.systemFont(ofSize: 10, weight: .medium)
                ], for: .normal)
                
                item.setTitleTextAttributes([
                    .font: UIFont.systemFont(ofSize: 10, weight: .semibold)
                ], for: .selected)
            }
        }
    }
    
    private func createSelectionIndicator() -> UIImage? {
        let size = CGSize(width: tabBar.frame.width / 5, height: 3)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        
        let context = UIGraphicsGetCurrentContext()
        context?.setFillColor((UIColor(named: "PrimaryColor") ?? UIColor.systemPink).cgColor)
        context?.fill(CGRect(origin: .zero, size: size))
        
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return image
    }
    
    override func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        // 添加选中动画
        guard let index = tabBar.items?.firstIndex(of: item),
              let view = tabBar.subviews[safe: index + 1] else { return }
        
        UIView.animate(withDuration: 0.1, animations: {
            view.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                view.transform = CGAffineTransform.identity
            }
        }
        
        // 触觉反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
}

// MARK: - Extensions

extension Array {
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
