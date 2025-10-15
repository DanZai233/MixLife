//
//  CocktailDetailViewController.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import UIKit

class CocktailDetailViewController: UIViewController {
    
    // MARK: - Properties
    
    weak var coordinator: DiscoverCoordinator?
    private let cocktail: Cocktail
    private let dataManager = DataManager.shared
    
    // MARK: - UI Components
    
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var cocktailImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .systemGray5
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .largeTitle
        label.textColor = .textPrimary
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .body
        label.textColor = .textSecondary
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var ratingView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    private lazy var ingredientsLabel: UILabel = {
        let label = UILabel()
        label.text = "📝 所需材料"
        label.font = .title3
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var ingredientsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    private lazy var instructionsLabel: UILabel = {
        let label = UILabel()
        label.text = "🔄 制作步骤"
        label.font = .title3
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var instructionsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    private lazy var makeButton: CustomButton = {
        let button = CustomButton.primary(title: "🔄 开始制作", size: .large)
        button.addTarget(self, action: #selector(makeButtonTapped), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Initialization
    
    init(cocktail: Cocktail) {
        self.cocktail = cocktail
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configureCocktail()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .backgroundColor
        title = cocktail.name
        
        setupNavigationBar()
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(cocktailImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(ratingView)
        contentView.addSubview(ingredientsLabel)
        contentView.addSubview(ingredientsStackView)
        contentView.addSubview(instructionsLabel)
        contentView.addSubview(instructionsStackView)
        contentView.addSubview(makeButton)
        
        setupConstraints()
    }
    
    private func setupNavigationBar() {
        // 添加收藏按钮
        let favoriteButton = UIBarButtonItem(
            image: UIImage(systemName: dataManager.isFavorite(cocktail.id) ? "heart.fill" : "heart"),
            style: .plain,
            target: self,
            action: #selector(favoriteButtonTapped)
        )
        
        // 添加分享按钮
        let shareButton = UIBarButtonItem(
            image: UIImage(systemName: "square.and.arrow.up"),
            style: .plain,
            target: self,
            action: #selector(shareButtonTapped)
        )
        
        navigationItem.rightBarButtonItems = [shareButton, favoriteButton]
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            cocktailImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cocktailImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cocktailImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cocktailImageView.heightAnchor.constraint(equalToConstant: 250),
            
            nameLabel.topAnchor.constraint(equalTo: cocktailImageView.bottomAnchor, constant: 20),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            descriptionLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            ratingView.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 12),
            ratingView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            ingredientsLabel.topAnchor.constraint(equalTo: ratingView.bottomAnchor, constant: 24),
            ingredientsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            ingredientsLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            ingredientsStackView.topAnchor.constraint(equalTo: ingredientsLabel.bottomAnchor, constant: 12),
            ingredientsStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            ingredientsStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            instructionsLabel.topAnchor.constraint(equalTo: ingredientsStackView.bottomAnchor, constant: 24),
            instructionsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            instructionsLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            instructionsStackView.topAnchor.constraint(equalTo: instructionsLabel.bottomAnchor, constant: 12),
            instructionsStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            instructionsStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            makeButton.topAnchor.constraint(equalTo: instructionsStackView.bottomAnchor, constant: 32),
            makeButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            makeButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            makeButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }
    
    // MARK: - Configuration
    
    private func configureCocktail() {
        nameLabel.text = cocktail.name
        descriptionLabel.text = cocktail.description
        
        // 设置评分和信息
        setupRatingView()
        
        // 设置材料列表
        setupIngredients()
        
        // 设置制作步骤
        setupInstructions()
        
        // 设置图片占位符
        cocktailImageView.backgroundColor = cocktail.category.color.withAlphaComponent(0.3)
        
        // 添加图片占位符文字
        let placeholderLabel = UILabel()
        placeholderLabel.text = cocktail.category.icon
        placeholderLabel.font = .systemFont(ofSize: 60)
        placeholderLabel.textAlignment = .center
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        cocktailImageView.addSubview(placeholderLabel)
        
        NSLayoutConstraint.activate([
            placeholderLabel.centerXAnchor.constraint(equalTo: cocktailImageView.centerXAnchor),
            placeholderLabel.centerYAnchor.constraint(equalTo: cocktailImageView.centerYAnchor)
        ])
    }
    
    private func setupRatingView() {
        // 清除现有视图
        ratingView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        // 评分星星
        let starsLabel = UILabel()
        starsLabel.text = String(repeating: "⭐", count: Int(cocktail.rating))
        starsLabel.font = .caption1
        
        let ratingLabel = UILabel()
        ratingLabel.text = cocktail.ratingText
        ratingLabel.font = .caption1
        ratingLabel.textColor = .textSecondary
        
        let timeLabel = UILabel()
        timeLabel.text = "🕐 \(cocktail.preparationTimeText)"
        timeLabel.font = .caption1
        timeLabel.textColor = .textSecondary
        
        let difficultyLabel = UILabel()
        difficultyLabel.text = "🥃 \(cocktail.difficulty.rawValue)"
        difficultyLabel.font = .caption1
        difficultyLabel.textColor = cocktail.difficulty.color
        
        ratingView.addArrangedSubview(starsLabel)
        ratingView.addArrangedSubview(ratingLabel)
        ratingView.addArrangedSubview(timeLabel)
        ratingView.addArrangedSubview(difficultyLabel)
    }
    
    private func setupIngredients() {
        // 清除现有视图
        ingredientsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for ingredient in cocktail.ingredients {
            let ingredientView = createIngredientView(ingredient)
            ingredientsStackView.addArrangedSubview(ingredientView)
        }
    }
    
    private func createIngredientView(_ cocktailIngredient: CocktailIngredient) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = .cardBackgroundColor
        containerView.layer.cornerRadius = 8
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        let statusIcon = UILabel()
        let hasIngredient = dataManager.getInventoryItem(for: cocktailIngredient.ingredient) != nil
        statusIcon.text = hasIngredient ? "✅" : "❌"
        statusIcon.font = .body
        statusIcon.translatesAutoresizingMaskIntoConstraints = false
        
        let nameLabel = UILabel()
        nameLabel.text = cocktailIngredient.ingredient.name
        nameLabel.font = .listItemTitle
        nameLabel.textColor = .textPrimary
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let amountLabel = UILabel()
        amountLabel.text = "\(cocktailIngredient.amount)\(cocktailIngredient.unit.abbreviation)"
        amountLabel.font = .listItemSubtitle
        amountLabel.textColor = .textSecondary
        amountLabel.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(statusIcon)
        containerView.addSubview(nameLabel)
        containerView.addSubview(amountLabel)
        
        NSLayoutConstraint.activate([
            containerView.heightAnchor.constraint(equalToConstant: 60),
            
            statusIcon.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            statusIcon.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            
            nameLabel.leadingAnchor.constraint(equalTo: statusIcon.trailingAnchor, constant: 12),
            nameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            
            amountLabel.leadingAnchor.constraint(equalTo: statusIcon.trailingAnchor, constant: 12),
            amountLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 2),
            amountLabel.trailingAnchor.constraint(lessThanOrEqualTo: containerView.trailingAnchor, constant: -16)
        ])
        
        return containerView
    }
    
    private func setupInstructions() {
        // 清除现有视图
        instructionsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for (index, instruction) in cocktail.instructions.enumerated() {
            let instructionView = createInstructionView(instruction, step: index + 1)
            instructionsStackView.addArrangedSubview(instructionView)
        }
    }
    
    private func createInstructionView(_ instruction: String, step: Int) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = .cardBackgroundColor
        containerView.layer.cornerRadius = 8
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        let stepLabel = UILabel()
        stepLabel.text = "\(step)"
        stepLabel.font = .title3
        stepLabel.textColor = .white
        stepLabel.textAlignment = .center
        stepLabel.backgroundColor = .primaryColor
        stepLabel.layer.cornerRadius = 15
        stepLabel.layer.masksToBounds = true
        stepLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let instructionLabel = UILabel()
        instructionLabel.text = instruction
        instructionLabel.font = .body
        instructionLabel.textColor = .textPrimary
        instructionLabel.numberOfLines = 0
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(stepLabel)
        containerView.addSubview(instructionLabel)
        
        NSLayoutConstraint.activate([
            stepLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            stepLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            stepLabel.widthAnchor.constraint(equalToConstant: 30),
            stepLabel.heightAnchor.constraint(equalToConstant: 30),
            
            instructionLabel.leadingAnchor.constraint(equalTo: stepLabel.trailingAnchor, constant: 12),
            instructionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            instructionLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            instructionLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        ])
        
        return containerView
    }
    
    // MARK: - Actions
    
    @objc private func favoriteButtonTapped() {
        let isFavorite = dataManager.isFavorite(cocktail.id)
        
        if isFavorite {
            dataManager.removeFromFavorites(cocktail.id)
        } else {
            dataManager.addToFavorites(cocktail.id)
        }
        
        // 更新按钮图标
        let iconName = dataManager.isFavorite(cocktail.id) ? "heart.fill" : "heart"
        navigationItem.rightBarButtonItems?.last?.image = UIImage(systemName: iconName)
        
        // 触觉反馈
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    @objc private func shareButtonTapped() {
        let shareText = """
        🍸 \(cocktail.name)
        
        \(cocktail.description)
        
        ⭐ 评分: \(cocktail.ratingText)
        🕐 制作时间: \(cocktail.preparationTimeText)
        🥃 难度: \(cocktail.difficulty.rawValue)
        
        来自 MixLife 调酒助手
        """
        
        let activityVC = UIActivityViewController(activityItems: [shareText], applicationActivities: nil)
        
        // iPad 支持
        if let popover = activityVC.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItems?.first
        }
        
        present(activityVC, animated: true)
    }
    
    @objc private func makeButtonTapped() {
        // 检查材料是否齐全
        let missingIngredients = cocktail.ingredients.compactMap { ingredient in
            dataManager.getInventoryItem(for: ingredient.ingredient) == nil ? ingredient.ingredient : nil
        }
        
        if missingIngredients.isEmpty {
            startMaking()
        } else {
            showMissingIngredientsAlert(missingIngredients)
        }
    }
    
    private func startMaking() {
        let alert = UIAlertController(
            title: "开始制作",
            message: "准备开始制作 \(cocktail.name)！",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "开始", style: .default) { [weak self] _ in
            self?.recordMaking()
        })
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func showMissingIngredientsAlert(_ missingIngredients: [Ingredient]) {
        let ingredientNames = missingIngredients.map { $0.name }.joined(separator: "、")
        
        let alert = UIAlertController(
            title: "材料不足",
            message: "缺少以下材料：\(ingredientNames)\n\n是否要添加到购物清单？",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "添加到购物清单", style: .default) { _ in
            // TODO: 添加到购物清单
        })
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func recordMaking() {
        // 创建制作记录
        let record = CocktailMakingRecord(
            cocktailId: cocktail.id.uuidString,
            cocktailName: cocktail.name,
            difficulty: cocktail.difficulty,
            ingredientsUsed: cocktail.ingredients.map { $0.ingredient.id.uuidString }
        )
        
        dataManager.addMakingRecord(record)
        
        // 消耗库存材料
        for ingredient in cocktail.ingredients {
            if let item = dataManager.getInventoryItem(for: ingredient.ingredient) {
                // 简化：每次制作消耗一定比例的材料
                let consumeAmount = ingredient.amount * 0.1 // 消耗10%
                _ = InventoryManager.shared.consumeIngredient(
                    ingredient.ingredient,
                    amount: consumeAmount,
                    unit: ingredient.unit
                )
            }
        }
        
        // 显示成功消息
        let alert = UIAlertController(
            title: "制作完成！",
            message: "🎉 恭喜完成 \(cocktail.name) 的制作！",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "太棒了！", style: .default))
        
        present(alert, animated: true)
    }
}

// MARK: - Placeholder View Controllers

class SearchViewController: UIViewController {
    weak var coordinator: DiscoverCoordinator?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .backgroundColor
        title = "搜索"
        
        let label = UILabel()
        label.text = "🔍 搜索功能开发中..."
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
