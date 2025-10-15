//
//  RecommendationsViewController.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import UIKit
import Combine

class RecommendationsViewController: UIViewController {
    
    // MARK: - Properties
    
    weak var coordinator: RecommendationsCoordinator?
    private let recommendationEngine = RecommendationEngine.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - UI Components
    
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.refreshControl = refreshControl
        return scrollView
    }()
    
    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var refreshControl: UIRefreshControl = {
        let control = UIRefreshControl()
        control.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        return control
    }()
    
    private lazy var headerLabel: UILabel = {
        let label = UILabel()
        label.text = "🎯 为你推荐"
        label.font = .largeTitle
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "基于你的材料库存"
        label.font = .subheadline
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var availableSection: RecommendationSectionView = {
        let view = RecommendationSectionView(
            title: "✅ 立即可做",
            subtitle: "材料齐全，马上就能制作"
        )
        view.delegate = self
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var almostAvailableSection: RecommendationSectionView = {
        let view = RecommendationSectionView(
            title: "⚠️ 差一样",
            subtitle: "只差一两种材料就能制作"
        )
        view.delegate = self
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var shoppingSection: ShoppingSectionView = {
        let view = ShoppingSectionView()
        view.delegate = self
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var trendingSection: RecommendationSectionView = {
        let view = RecommendationSectionView(
            title: "📈 趋势推荐",
            subtitle: "热门和个性化推荐"
        )
        view.delegate = self
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        loadRecommendations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshRecommendations()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .backgroundColor
        title = "推荐"
        
        setupNavigationBar()
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(headerLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(availableSection)
        contentView.addSubview(almostAvailableSection)
        contentView.addSubview(shoppingSection)
        contentView.addSubview(trendingSection)
        
        setupConstraints()
    }
    
    private func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = true
        
        let refreshButton = UIBarButtonItem(
            image: UIImage(systemName: "arrow.clockwise"),
            style: .plain,
            target: self,
            action: #selector(refreshButtonTapped)
        )
        
        navigationItem.rightBarButtonItem = refreshButton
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
            
            headerLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            headerLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            headerLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            subtitleLabel.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            availableSection.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 24),
            availableSection.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            availableSection.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            almostAvailableSection.topAnchor.constraint(equalTo: availableSection.bottomAnchor, constant: 24),
            almostAvailableSection.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            almostAvailableSection.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            shoppingSection.topAnchor.constraint(equalTo: almostAvailableSection.bottomAnchor, constant: 24),
            shoppingSection.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            shoppingSection.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            trendingSection.topAnchor.constraint(equalTo: shoppingSection.bottomAnchor, constant: 24),
            trendingSection.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            trendingSection.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            trendingSection.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupBindings() {
        recommendationEngine.$currentRecommendations
            .receive(on: DispatchQueue.main)
            .sink { [weak self] recommendations in
                self?.updateRecommendations(recommendations)
                self?.refreshControl.endRefreshing()
            }
            .store(in: &cancellables)
        
        recommendationEngine.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.refreshControl.beginRefreshing()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    
    private func loadRecommendations() {
        if let recommendations = recommendationEngine.currentRecommendations {
            updateRecommendations(recommendations)
        } else {
            refreshRecommendations()
        }
    }
    
    private func refreshRecommendations() {
        recommendationEngine.refreshRecommendations()
    }
    
    private func updateRecommendations(_ recommendations: RecommendationResult?) {
        guard let recommendations = recommendations else { return }
        
        // 更新各个区域
        availableSection.configure(with: recommendations.availableCocktails.map { $0.cocktail })
        almostAvailableSection.configure(with: recommendations.almostAvailable.map { $0.cocktail })
        shoppingSection.configure(with: recommendations.shoppingList)
        trendingSection.configure(with: recommendations.trendingCocktails)
        
        // 更新副标题
        let updateTime = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .short)
        subtitleLabel.text = "基于库存 · 更新于\(updateTime)"
    }
    
    // MARK: - Actions
    
    @objc private func refreshButtonTapped() {
        refreshRecommendations()
    }
    
    @objc private func refreshData() {
        refreshRecommendations()
    }
}

// MARK: - RecommendationSectionViewDelegate

extension RecommendationsViewController: RecommendationSectionViewDelegate {
    
    func recommendationSectionView(_ view: RecommendationSectionView, didSelectCocktail cocktail: Cocktail) {
        coordinator?.showCocktailDetail(cocktail)
    }
}

// MARK: - ShoppingSectionViewDelegate

extension RecommendationsViewController: ShoppingSectionViewDelegate {
    
    func shoppingSectionViewDidTapShoppingList(_ view: ShoppingSectionView) {
        coordinator?.showShoppingList()
    }
    
    func shoppingSectionView(_ view: ShoppingSectionView, didSelectShoppingItem item: ShoppingItem) {
        showShoppingItemDetail(item)
    }
    
    private func showShoppingItemDetail(_ item: ShoppingItem) {
        let alert = UIAlertController(
            title: item.ingredient.name,
            message: """
            可解锁: \(item.unlocksCocktails.count) 款鸡尾酒
            预计价格: ¥\(item.estimatedPrice ?? 0)
            优先级: \(item.priority.rawValue)
            """,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - Custom Views

class RecommendationSectionView: UIView {
    
    weak var delegate: RecommendationSectionViewDelegate?
    private var cocktails: [Cocktail] = []
    
    private let titleLabel: UILabel
    private let subtitleLabel: UILabel
    private let collectionView: UICollectionView
    private let emptyLabel: UILabel
    
    init(title: String, subtitle: String) {
        titleLabel = UILabel()
        subtitleLabel = UILabel()
        
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 160, height: 200)
        layout.minimumInteritemSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        emptyLabel = UILabel()
        
        super.init(frame: .zero)
        
        setupUI(title: title, subtitle: subtitle)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI(title: String, subtitle: String) {
        titleLabel.text = title
        titleLabel.font = .title3
        titleLabel.textColor = .textPrimary
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        subtitleLabel.text = subtitle
        subtitleLabel.font = .caption1
        subtitleLabel.textColor = .textSecondary
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(RecommendationCocktailCell.self, forCellWithReuseIdentifier: "RecommendationCocktailCell")
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        
        emptyLabel.text = "暂无推荐"
        emptyLabel.font = .body
        emptyLabel.textColor = .textSecondary
        emptyLabel.textAlignment = .center
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyLabel.isHidden = true
        
        addSubview(titleLabel)
        addSubview(subtitleLabel)
        addSubview(collectionView)
        addSubview(emptyLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            subtitleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            
            collectionView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 12),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor),
            collectionView.heightAnchor.constraint(equalToConstant: 200),
            collectionView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            emptyLabel.centerXAnchor.constraint(equalTo: collectionView.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: collectionView.centerYAnchor)
        ])
    }
    
    func configure(with cocktails: [Cocktail]) {
        self.cocktails = cocktails
        collectionView.reloadData()
        
        let isEmpty = cocktails.isEmpty
        emptyLabel.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }
}

extension RecommendationSectionView: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return cocktails.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "RecommendationCocktailCell", for: indexPath) as! RecommendationCocktailCell
        cell.configure(with: cocktails[indexPath.item])
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let cocktail = cocktails[indexPath.item]
        delegate?.recommendationSectionView(self, didSelectCocktail: cocktail)
    }
}

class ShoppingSectionView: UIView {
    
    weak var delegate: ShoppingSectionViewDelegate?
    private var shoppingItems: [ShoppingItem] = []
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "🛒 购物建议"
        label.font = .title3
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "购买这些材料解锁更多鸡尾酒"
        label.font = .caption1
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ShoppingItemCell.self, forCellReuseIdentifier: "ShoppingItemCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.isScrollEnabled = false
        return tableView
    }()
    
    private lazy var generateListButton: CustomButton = {
        let button = CustomButton.primary(title: "📋 生成购物清单", size: .medium)
        button.addTarget(self, action: #selector(generateListTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var emptyLabel: UILabel = {
        let label = UILabel()
        label.text = "暂无购物建议"
        label.font = .body
        label.textColor = .textSecondary
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        addSubview(titleLabel)
        addSubview(subtitleLabel)
        addSubview(tableView)
        addSubview(generateListButton)
        addSubview(emptyLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            subtitleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            
            tableView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            generateListButton.topAnchor.constraint(equalTo: tableView.bottomAnchor, constant: 16),
            generateListButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            generateListButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            generateListButton.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            emptyLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            emptyLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 40)
        ])
    }
    
    func configure(with items: [ShoppingItem]) {
        shoppingItems = items
        tableView.reloadData()
        
        let isEmpty = items.isEmpty
        emptyLabel.isHidden = !isEmpty
        tableView.isHidden = isEmpty
        generateListButton.isHidden = isEmpty
        
        if !isEmpty {
            // 更新表格高度
            let height = CGFloat(min(items.count, 3)) * 80
            tableView.heightAnchor.constraint(equalToConstant: height).isActive = true
        }
    }
    
    @objc private func generateListTapped() {
        delegate?.shoppingSectionViewDidTapShoppingList(self)
    }
}

extension ShoppingSectionView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return min(shoppingItems.count, 3) // 最多显示3个
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ShoppingItemCell", for: indexPath) as! ShoppingItemCell
        cell.configure(with: shoppingItems[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = shoppingItems[indexPath.row]
        delegate?.shoppingSectionView(self, didSelectShoppingItem: item)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
}

// MARK: - Delegates

protocol RecommendationSectionViewDelegate: AnyObject {
    func recommendationSectionView(_ view: RecommendationSectionView, didSelectCocktail cocktail: Cocktail)
}

protocol ShoppingSectionViewDelegate: AnyObject {
    func shoppingSectionViewDidTapShoppingList(_ view: ShoppingSectionView)
    func shoppingSectionView(_ view: ShoppingSectionView, didSelectShoppingItem item: ShoppingItem)
}

// MARK: - Cells

class RecommendationCocktailCell: UICollectionViewCell {
    
    private lazy var cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .cardBackgroundColor
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        view.layer.shadowOpacity = 0.1
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .systemGray5
        imageView.layer.cornerRadius = 8
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .cardTitle
        label.textColor = .textPrimary
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var ratingLabel: UILabel = {
        let label = UILabel()
        label.font = .caption1
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.font = .caption2
        label.textAlignment = .center
        label.layer.cornerRadius = 4
        label.layer.masksToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        contentView.addSubview(cardView)
        cardView.addSubview(imageView)
        cardView.addSubview(nameLabel)
        cardView.addSubview(ratingLabel)
        cardView.addSubview(statusLabel)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            imageView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            imageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            imageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            imageView.heightAnchor.constraint(equalToConstant: 80),
            
            nameLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 8),
            nameLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            
            ratingLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            ratingLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            ratingLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            
            statusLabel.topAnchor.constraint(equalTo: ratingLabel.bottomAnchor, constant: 8),
            statusLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            statusLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
            statusLabel.bottomAnchor.constraint(lessThanOrEqualTo: cardView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with cocktail: Cocktail) {
        nameLabel.text = cocktail.name
        ratingLabel.text = "⭐ \(cocktail.ratingText) | 🕐 \(cocktail.preparationTimeText)"
        
        // 设置状态
        statusLabel.text = "💚 可制作"
        statusLabel.textColor = .white
        statusLabel.backgroundColor = .successColor
        
        // 设置图片占位符
        imageView.backgroundColor = cocktail.category.color.withAlphaComponent(0.3)
        
        let placeholderLabel = UILabel()
        placeholderLabel.text = cocktail.category.icon
        placeholderLabel.font = .systemFont(ofSize: 30)
        placeholderLabel.textAlignment = .center
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        imageView.addSubview(placeholderLabel)
        
        NSLayoutConstraint.activate([
            placeholderLabel.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            placeholderLabel.centerYAnchor.constraint(equalTo: imageView.centerYAnchor)
        ])
    }
}

class ShoppingItemCell: UITableViewCell {
    
    private lazy var cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .cardBackgroundColor
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 1)
        view.layer.shadowRadius = 3
        view.layer.shadowOpacity = 0.1
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var iconLabel: UILabel = {
        let label = UILabel()
        label.font = .title2
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .listItemTitle
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var detailLabel: UILabel = {
        let label = UILabel()
        label.font = .listItemSubtitle
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var priceLabel: UILabel = {
        let label = UILabel()
        label.font = .price
        label.textColor = .primaryColor
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(cardView)
        cardView.addSubview(iconLabel)
        cardView.addSubview(nameLabel)
        cardView.addSubview(detailLabel)
        cardView.addSubview(priceLabel)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            
            iconLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            iconLabel.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            iconLabel.widthAnchor.constraint(equalToConstant: 40),
            
            nameLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            nameLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: priceLabel.leadingAnchor, constant: -8),
            
            detailLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            detailLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 12),
            detailLabel.trailingAnchor.constraint(lessThanOrEqualTo: priceLabel.leadingAnchor, constant: -8),
            detailLabel.bottomAnchor.constraint(lessThanOrEqualTo: cardView.bottomAnchor, constant: -12),
            
            priceLabel.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            priceLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            priceLabel.widthAnchor.constraint(equalToConstant: 80)
        ])
    }
    
    func configure(with item: ShoppingItem) {
        iconLabel.text = item.ingredient.categoryIcon
        nameLabel.text = item.ingredient.name
        detailLabel.text = "可解锁: \(item.unlocksCocktails.count)款鸡尾酒"
        
        if let price = item.estimatedPrice {
            priceLabel.text = "¥\(Int(price))"
        } else {
            priceLabel.text = "价格未知"
        }
    }
}

// MARK: - Placeholder View Controllers

class ShoppingListViewController: UIViewController {
    weak var coordinator: RecommendationsCoordinator?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .backgroundColor
        title = "购物清单"
        
        let label = UILabel()
        label.text = "📋 购物清单功能开发中..."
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
