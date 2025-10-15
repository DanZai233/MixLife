//
//  FavoritesViewController.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import UIKit

class FavoritesViewController: UIViewController {
    
    weak var coordinator: FavoritesCoordinator?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .backgroundColor
        title = "收藏"
        
        navigationController?.navigationBar.prefersLargeTitles = true
        
        let label = UILabel()
        label.text = "⭐ 收藏功能开发中..."
        label.font = .title2
        label.textColor = .textSecondary
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

class MakingHistoryViewController: UIViewController {
    weak var coordinator: FavoritesCoordinator?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .backgroundColor
        title = "制作记录"
        
        let label = UILabel()
        label.text = "📝 制作记录功能开发中..."
        label.font = .title2
        label.textColor = .textSecondary
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}
