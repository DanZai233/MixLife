//
//  DiscoverViewController.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import UIKit
import Combine

class DiscoverViewController: UIViewController {
    
    // MARK: - Properties
    
    weak var coordinator: DiscoverCoordinator?
    private let dataManager = DataManager.shared
    private let recommendationEngine = RecommendationEngine.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - UI Components
    
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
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
    
    private lazy var searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.placeholder = "搜索你想要的鸡尾酒..."
        searchBar.searchBarStyle = .minimal
        searchBar.delegate = self
        return searchBar
    }()
    
    private lazy var todayRecommendationView: TodayRecommendationView = {
        let view = TodayRecommendationView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.delegate = self
        return view
    }()
    
    private lazy var categoriesView: CategoriesCollectionView = {
        let view = CategoriesCollectionView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.delegate = self
        return view
    }()
    
    private lazy var popularCocktailsView: PopularCocktailsView = {
        let view = PopularCocktailsView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.delegate = self
        return view
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        loadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .backgroundColor
        title = "MixLife"
        
        // 设置导航栏
        setupNavigationBar()
        
        // 添加子视图
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(searchBar)
        contentView.addSubview(todayRecommendationView)
        contentView.addSubview(categoriesView)
        contentView.addSubview(popularCocktailsView)
        
        setupConstraints()
    }
    
    private func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = true
        
        // 添加搜索按钮
        let searchButton = UIBarButtonItem(
            image: UIImage(systemName: "magnifyingglass"),
            style: .plain,
            target: self,
            action: #selector(searchButtonTapped)
        )
        
        navigationItem.rightBarButtonItem = searchButton
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // SearchBar
            searchBar.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            searchBar.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            searchBar.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Today Recommendation
            todayRecommendationView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 20),
            todayRecommendationView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            todayRecommendationView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            todayRecommendationView.heightAnchor.constraint(equalToConstant: 200),
            
            // Categories
            categoriesView.topAnchor.constraint(equalTo: todayRecommendationView.bottomAnchor, constant: 24),
            categoriesView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            categoriesView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            categoriesView.heightAnchor.constraint(equalToConstant: 120),
            
            // Popular Cocktails
            popularCocktailsView.topAnchor.constraint(equalTo: categoriesView.bottomAnchor, constant: 24),
            popularCocktailsView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            popularCocktailsView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            popularCocktailsView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupBindings() {
        // 监听数据变化
        dataManager.$cocktails
            .receive(on: DispatchQueue.main)
            .sink { [weak self] cocktails in
                self?.updatePopularCocktails(cocktails)
            }
            .store(in: &cancellables)
        
        // 监听推荐变化
        recommendationEngine.$currentRecommendations
            .receive(on: DispatchQueue.main)
            .sink { [weak self] recommendations in
                self?.updateTodayRecommendation(recommendations)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    
    private func loadData() {
        // 加载鸡尾酒数据
        let cocktails = dataManager.loadCocktails()
        updatePopularCocktails(cocktails)
        
        // 加载今日推荐
        if let recommendation = recommendationEngine.getTodayRecommendation() {
            todayRecommendationView.configure(with: recommendation)
        }
        
        // 设置分类数据
        categoriesView.configure(with: CocktailCategory.allCases)
    }
    
    @objc private func refreshData() {
        // 刷新推荐
        recommendationEngine.refreshRecommendations()
        
        // 延迟停止刷新动画
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.refreshControl.endRefreshing()
        }
    }
    
    // MARK: - UI Updates
    
    private func updateTodayRecommendation(_ recommendations: RecommendationResult?) {
        if let recommendation = recommendationEngine.getTodayRecommendation() {
            todayRecommendationView.configure(with: recommendation)
        }
    }
    
    private func updatePopularCocktails(_ cocktails: [Cocktail]) {
        // 按评分排序，取前10个
        let popularCocktails = cocktails
            .sorted { $0.rating > $1.rating }
            .prefix(10)
            .map { Array($0) }
        
        popularCocktailsView.configure(with: popularCocktails)
    }
    
    // MARK: - Actions
    
    @objc private func searchButtonTapped() {
        coordinator?.showSearch()
    }
}

// MARK: - UISearchBarDelegate

extension DiscoverViewController: UISearchBarDelegate {
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        
        guard let query = searchBar.text, !query.isEmpty else { return }
        
        // 执行搜索
        let results = dataManager.searchCocktails(query: query)
        
        // 显示搜索结果
        showSearchResults(results, query: query)
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        searchBar.resignFirstResponder()
    }
    
    private func showSearchResults(_ results: [Cocktail], query: String) {
        let alertController = UIAlertController(
            title: "搜索结果",
            message: "找到 \(results.count) 个结果",
            preferredStyle: .alert
        )
        
        if results.isEmpty {
            alertController.message = "没有找到相关的鸡尾酒"
        } else {
            // 显示前3个结果
            let topResults = results.prefix(3)
            let resultText = topResults.map { $0.name }.joined(separator: "\n")
            alertController.message = "找到 \(results.count) 个结果:\n\n\(resultText)"
        }
        
        alertController.addAction(UIAlertAction(title: "确定", style: .default))
        present(alertController, animated: true)
    }
}

// MARK: - TodayRecommendationViewDelegate

extension DiscoverViewController: TodayRecommendationViewDelegate {
    
    func todayRecommendationView(_ view: TodayRecommendationView, didSelectCocktail cocktail: Cocktail) {
        coordinator?.showCocktailDetail(cocktail)
    }
}

// MARK: - CategoriesCollectionViewDelegate

extension DiscoverViewController: CategoriesCollectionViewDelegate {
    
    func categoriesView(_ view: CategoriesCollectionView, didSelectCategory category: CocktailCategory) {
        let cocktails = dataManager.getCocktailsByCategory(category)
        showCategoryResults(cocktails, category: category)
    }
    
    private func showCategoryResults(_ cocktails: [Cocktail], category: CocktailCategory) {
        let alertController = UIAlertController(
            title: category.rawValue,
            message: "找到 \(cocktails.count) 款鸡尾酒",
            preferredStyle: .alert
        )
        
        if !cocktails.isEmpty {
            let topCocktails = cocktails.prefix(3)
            let cocktailText = topCocktails.map { $0.name }.joined(separator: "\n")
            alertController.message = "找到 \(cocktails.count) 款鸡尾酒:\n\n\(cocktailText)"
        }
        
        alertController.addAction(UIAlertAction(title: "确定", style: .default))
        present(alertController, animated: true)
    }
}

// MARK: - PopularCocktailsViewDelegate

extension DiscoverViewController: PopularCocktailsViewDelegate {
    
    func popularCocktailsView(_ view: PopularCocktailsView, didSelectCocktail cocktail: Cocktail) {
        coordinator?.showCocktailDetail(cocktail)
    }
}

// MARK: - Placeholder Views

// 今日推荐视图
class TodayRecommendationView: UIView {
    
    weak var delegate: TodayRecommendationViewDelegate?
    private var currentCocktail: Cocktail?
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "🎯 今日推荐"
        label.font = .title3
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .cardBackgroundColor
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 8
        view.layer.shadowOpacity = 0.1
        view.translatesAutoresizingMaskIntoConstraints = false
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cardTapped))
        view.addGestureRecognizer(tapGesture)
        
        return view
    }()
    
    private lazy var cocktailNameLabel: UILabel = {
        let label = UILabel()
        label.font = .title2
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .subheadline
        label.textColor = .textSecondary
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
        addSubview(cardView)
        
        cardView.addSubview(cocktailNameLabel)
        cardView.addSubview(descriptionLabel)
        cardView.addSubview(ratingLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            
            cardView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            cardView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            cocktailNameLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            cocktailNameLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            cocktailNameLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            
            descriptionLabel.topAnchor.constraint(equalTo: cocktailNameLabel.bottomAnchor, constant: 8),
            descriptionLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            
            ratingLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 8),
            ratingLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            ratingLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            ratingLabel.bottomAnchor.constraint(lessThanOrEqualTo: cardView.bottomAnchor, constant: -16)
        ])
    }
    
    func configure(with cocktail: Cocktail) {
        currentCocktail = cocktail
        cocktailNameLabel.text = cocktail.name
        descriptionLabel.text = cocktail.description
        ratingLabel.text = "⭐ \(cocktail.ratingText) | 🕐 \(cocktail.preparationTimeText)"
    }
    
    @objc private func cardTapped() {
        guard let cocktail = currentCocktail else { return }
        delegate?.todayRecommendationView(self, didSelectCocktail: cocktail)
    }
}

// 分类视图
class CategoriesCollectionView: UIView {
    
    weak var delegate: CategoriesCollectionViewDelegate?
    private var categories: [CocktailCategory] = []
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "📂 热门分类"
        label.font = .title3
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 80, height: 80)
        layout.minimumInteritemSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(CategoryCell.self, forCellWithReuseIdentifier: "CategoryCell")
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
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
        addSubview(collectionView)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            
            collectionView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    func configure(with categories: [CocktailCategory]) {
        self.categories = categories
        collectionView.reloadData()
    }
}

// 热门鸡尾酒视图
class PopularCocktailsView: UIView {
    
    weak var delegate: PopularCocktailsViewDelegate?
    private var cocktails: [Cocktail] = []
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "🔥 热门鸡尾酒"
        label.font = .title3
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(CocktailCell.self, forCellReuseIdentifier: "CocktailCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.isScrollEnabled = false
        return tableView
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
        addSubview(tableView)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    func configure(with cocktails: [Cocktail]) {
        self.cocktails = cocktails
        tableView.reloadData()
        
        // 更新表格高度约束
        let height = CGFloat(cocktails.count) * 80 + 20
        tableView.heightAnchor.constraint(equalToConstant: height).isActive = true
    }
}

// MARK: - Delegates

protocol TodayRecommendationViewDelegate: AnyObject {
    func todayRecommendationView(_ view: TodayRecommendationView, didSelectCocktail cocktail: Cocktail)
}

protocol CategoriesCollectionViewDelegate: AnyObject {
    func categoriesView(_ view: CategoriesCollectionView, didSelectCategory category: CocktailCategory)
}

protocol PopularCocktailsViewDelegate: AnyObject {
    func popularCocktailsView(_ view: PopularCocktailsView, didSelectCocktail cocktail: Cocktail)
}

// MARK: - Collection View Extensions

extension CategoriesCollectionView: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return categories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath) as! CategoryCell
        cell.configure(with: categories[indexPath.item])
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let category = categories[indexPath.item]
        delegate?.categoriesView(self, didSelectCategory: category)
    }
}

// MARK: - Table View Extensions

extension PopularCocktailsView: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cocktails.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CocktailCell", for: indexPath) as! CocktailCell
        cell.configure(with: cocktails[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let cocktail = cocktails[indexPath.row]
        delegate?.popularCocktailsView(self, didSelectCocktail: cocktail)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
}

// MARK: - Placeholder Cells

class CategoryCell: UICollectionViewCell {
    
    private lazy var iconLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 24)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .caption1
        label.textAlignment = .center
        label.textColor = .textSecondary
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
        backgroundColor = .cardBackgroundColor
        layer.cornerRadius = 12
        
        addSubview(iconLabel)
        addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            iconLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            iconLabel.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -8),
            
            titleLabel.topAnchor.constraint(equalTo: iconLabel.bottomAnchor, constant: 4),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4)
        ])
    }
    
    func configure(with category: CocktailCategory) {
        iconLabel.text = category.icon
        titleLabel.text = category.rawValue
    }
}

class CocktailCell: UITableViewCell {
    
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
    
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .listItemTitle
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .listItemSubtitle
        label.textColor = .textSecondary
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
        cardView.addSubview(nameLabel)
        cardView.addSubview(descriptionLabel)
        cardView.addSubview(ratingLabel)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            
            nameLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),
            nameLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            
            descriptionLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            descriptionLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            
            ratingLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 4),
            ratingLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            ratingLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            ratingLabel.bottomAnchor.constraint(lessThanOrEqualTo: cardView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with cocktail: Cocktail) {
        nameLabel.text = cocktail.name
        descriptionLabel.text = cocktail.description
        ratingLabel.text = "⭐ \(cocktail.ratingText) | 🕐 \(cocktail.preparationTimeText)"
    }
}
