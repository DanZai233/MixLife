//
//  InventoryViewController.swift
//  MixLife
//
//  Created by Developer on 2025-10-15.
//

import UIKit
import Combine

class InventoryViewController: UIViewController {
    
    // MARK: - Properties
    
    weak var coordinator: InventoryCoordinator?
    private let dataManager = DataManager.shared
    private let inventoryManager = InventoryManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    private var inventoryItems: [InventoryItem] = []
    private var filteredItems: [InventoryItem] = []
    private var selectedCategory: IngredientCategory?
    
    // MARK: - UI Components
    
    private lazy var searchController: UISearchController = {
        let controller = UISearchController(searchResultsController: nil)
        controller.searchResultsUpdater = self
        controller.obscuresBackgroundDuringPresentation = false
        controller.searchBar.placeholder = "搜索材料或品牌..."
        return controller
    }()
    
    private lazy var statsView: InventoryStatsView = {
        let view = InventoryStatsView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var categorySegmentedControl: UISegmentedControl = {
        let items = ["全部"] + IngredientCategory.allCases.map { $0.rawValue }
        let control = UISegmentedControl(items: items)
        control.selectedSegmentIndex = 0
        control.addTarget(self, action: #selector(categoryChanged), for: .valueChanged)
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .grouped)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(InventoryItemCell.self, forCellReuseIdentifier: "InventoryItemCell")
        tableView.backgroundColor = .groupedBackgroundColor
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    private lazy var emptyStateView: EmptyStateView = {
        let view = EmptyStateView(
            image: UIImage(systemName: "archivebox"),
            title: "库存为空",
            message: "还没有添加任何材料\n点击右上角的 + 号开始添加吧！"
        )
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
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
        refreshData()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .groupedBackgroundColor
        title = "我的酒柜"
        
        setupNavigationBar()
        
        view.addSubview(statsView)
        view.addSubview(categorySegmentedControl)
        view.addSubview(tableView)
        view.addSubview(emptyStateView)
        
        setupConstraints()
    }
    
    private func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.searchController = searchController
        
        // 添加按钮
        let addButton = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(addButtonTapped)
        )
        
        let moreButton = UIBarButtonItem(
            image: UIImage(systemName: "ellipsis.circle"),
            style: .plain,
            target: self,
            action: #selector(moreButtonTapped)
        )
        
        navigationItem.rightBarButtonItems = [addButton, moreButton]
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            statsView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            statsView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statsView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            statsView.heightAnchor.constraint(equalToConstant: 100),
            
            categorySegmentedControl.topAnchor.constraint(equalTo: statsView.bottomAnchor, constant: 16),
            categorySegmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categorySegmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            tableView.topAnchor.constraint(equalTo: categorySegmentedControl.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 32),
            emptyStateView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -32)
        ])
    }
    
    private func setupBindings() {
        dataManager.$inventoryItems
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                self?.inventoryItems = items
                self?.filterItems()
                self?.updateStatsView()
                self?.updateEmptyState()
            }
            .store(in: &cancellables)
        
        inventoryManager.$expiringItems
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    
    private func loadData() {
        inventoryItems = dataManager.loadInventoryItems()
        filterItems()
        updateStatsView()
        updateEmptyState()
    }
    
    private func refreshData() {
        inventoryManager.checkExpiringItems()
        loadData()
    }
    
    private func filterItems() {
        var items = inventoryItems
        
        // 按分类过滤
        if let category = selectedCategory {
            items = items.filter { $0.ingredient.category == category }
        }
        
        // 按搜索关键词过滤
        if let searchText = searchController.searchBar.text, !searchText.isEmpty {
            items = items.filter { item in
                item.ingredient.name.localizedCaseInsensitiveContains(searchText) ||
                (item.brand?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        // 按状态排序：过期 > 即将过期 > 库存不足 > 正常
        filteredItems = items.sorted { item1, item2 in
            let priority1 = item1.stockStatus.priority
            let priority2 = item2.stockStatus.priority
            
            if priority1 != priority2 {
                return priority1 > priority2
            }
            
            return item1.ingredient.name < item2.ingredient.name
        }
        
        tableView.reloadData()
    }
    
    private func updateStatsView() {
        let stats = dataManager.getInventoryStats()
        statsView.configure(with: stats)
    }
    
    private func updateEmptyState() {
        let isEmpty = filteredItems.isEmpty
        emptyStateView.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }
    
    // MARK: - Actions
    
    @objc private func addButtonTapped() {
        coordinator?.showAddIngredient()
    }
    
    @objc private func moreButtonTapped() {
        let alertController = UIAlertController(title: "更多操作", message: nil, preferredStyle: .actionSheet)
        
        alertController.addAction(UIAlertAction(title: "生成购物清单", style: .default) { [weak self] _ in
            self?.generateShoppingList()
        })
        
        alertController.addAction(UIAlertAction(title: "清理过期物品", style: .destructive) { [weak self] _ in
            self?.cleanupExpiredItems()
        })
        
        alertController.addAction(UIAlertAction(title: "导出库存报告", style: .default) { [weak self] _ in
            self?.exportInventoryReport()
        })
        
        alertController.addAction(UIAlertAction(title: "取消", style: .cancel))
        
        // iPad 支持
        if let popover = alertController.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItems?.last
        }
        
        present(alertController, animated: true)
    }
    
    @objc private func categoryChanged() {
        let selectedIndex = categorySegmentedControl.selectedSegmentIndex
        
        if selectedIndex == 0 {
            selectedCategory = nil
        } else {
            selectedCategory = IngredientCategory.allCases[selectedIndex - 1]
        }
        
        filterItems()
    }
    
    // MARK: - Helper Methods
    
    private func generateShoppingList() {
        let shoppingListText = inventoryManager.generateShoppingListText()
        
        let activityVC = UIActivityViewController(activityItems: [shoppingListText], applicationActivities: nil)
        
        if let popover = activityVC.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItems?.last
        }
        
        present(activityVC, animated: true)
    }
    
    private func cleanupExpiredItems() {
        let expiredItems = inventoryItems.filter { $0.isExpired }
        
        guard !expiredItems.isEmpty else {
            showAlert(title: "没有过期物品", message: "当前库存中没有过期的物品。")
            return
        }
        
        let alert = UIAlertController(
            title: "清理过期物品",
            message: "确定要删除 \(expiredItems.count) 个过期物品吗？",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            self?.inventoryManager.removeExpiredItems()
            self?.showAlert(title: "清理完成", message: "已删除 \(expiredItems.count) 个过期物品。")
        })
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func exportInventoryReport() {
        let report = inventoryManager.generateInventoryReport()
        let reportText = report.summaryText
        
        let activityVC = UIActivityViewController(activityItems: [reportText], applicationActivities: nil)
        
        if let popover = activityVC.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItems?.last
        }
        
        present(activityVC, animated: true)
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UISearchResultsUpdating

extension InventoryViewController: UISearchResultsUpdating {
    
    func updateSearchResults(for searchController: UISearchController) {
        filterItems()
    }
}

// MARK: - UITableViewDataSource

extension InventoryViewController: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        // 按分类分组
        let categories = Set(filteredItems.map { $0.ingredient.category })
        return categories.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let categories = Array(Set(filteredItems.map { $0.ingredient.category })).sorted { $0.rawValue < $1.rawValue }
        guard section < categories.count else { return 0 }
        
        let category = categories[section]
        return filteredItems.filter { $0.ingredient.category == category }.count
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        let categories = Array(Set(filteredItems.map { $0.ingredient.category })).sorted { $0.rawValue < $1.rawValue }
        guard section < categories.count else { return nil }
        
        let category = categories[section]
        let count = filteredItems.filter { $0.ingredient.category == category }.count
        return "\(category.icon) \(category.rawValue) (\(count)种)"
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "InventoryItemCell", for: indexPath) as! InventoryItemCell
        
        let categories = Array(Set(filteredItems.map { $0.ingredient.category })).sorted { $0.rawValue < $1.rawValue }
        let category = categories[indexPath.section]
        let categoryItems = filteredItems.filter { $0.ingredient.category == category }
        let item = categoryItems[indexPath.row]
        
        cell.configure(with: item)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension InventoryViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let categories = Array(Set(filteredItems.map { $0.ingredient.category })).sorted { $0.rawValue < $1.rawValue }
        let category = categories[indexPath.section]
        let categoryItems = filteredItems.filter { $0.ingredient.category == category }
        let item = categoryItems[indexPath.row]
        
        coordinator?.showIngredientDetail(item)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        
        let categories = Array(Set(filteredItems.map { $0.ingredient.category })).sorted { $0.rawValue < $1.rawValue }
        let category = categories[indexPath.section]
        let categoryItems = filteredItems.filter { $0.ingredient.category == category }
        let item = categoryItems[indexPath.row]
        
        let deleteAction = UIContextualAction(style: .destructive, title: "删除") { [weak self] _, _, completion in
            self?.deleteItem(item)
            completion(true)
        }
        deleteAction.image = UIImage(systemName: "trash")
        
        let editAction = UIContextualAction(style: .normal, title: "编辑") { [weak self] _, _, completion in
            self?.editItem(item)
            completion(true)
        }
        editAction.image = UIImage(systemName: "pencil")
        editAction.backgroundColor = .systemBlue
        
        return UISwipeActionsConfiguration(actions: [deleteAction, editAction])
    }
    
    private func deleteItem(_ item: InventoryItem) {
        let alert = UIAlertController(
            title: "删除材料",
            message: "确定要删除 \(item.ingredient.name) 吗？",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            self?.dataManager.removeInventoryItem(item)
        })
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func editItem(_ item: InventoryItem) {
        // TODO: 实现编辑功能
        showAlert(title: "编辑功能", message: "编辑功能开发中...")
    }
}

// MARK: - Placeholder Views and Cells

class InventoryStatsView: UIView {
    
    private lazy var totalLabel: UILabel = {
        let label = UILabel()
        label.font = .caption1
        label.textColor = .textSecondary
        label.text = "总计"
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var totalValueLabel: UILabel = {
        let label = UILabel()
        label.font = .title2
        label.textColor = .primaryColor
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var statusStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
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
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 4
        layer.shadowOpacity = 0.1
        
        addSubview(totalLabel)
        addSubview(totalValueLabel)
        addSubview(statusStackView)
        
        NSLayoutConstraint.activate([
            totalLabel.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            totalLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            
            totalValueLabel.topAnchor.constraint(equalTo: totalLabel.bottomAnchor, constant: 4),
            totalValueLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            
            statusStackView.topAnchor.constraint(equalTo: totalValueLabel.bottomAnchor, constant: 12),
            statusStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            statusStackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            statusStackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with stats: InventoryStats) {
        totalValueLabel.text = "\(stats.totalItems) 种"
        
        // 清除现有状态视图
        statusStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        // 添加状态统计
        addStatusView(title: "充足", count: stats.adequateStock, color: .successColor)
        addStatusView(title: "不足", count: stats.lowStock, color: .warningColor)
        addStatusView(title: "缺货", count: stats.outOfStock, color: .errorColor)
        addStatusView(title: "过期", count: stats.expired, color: .errorColor)
    }
    
    private func addStatusView(title: String, count: Int, color: UIColor) {
        let containerView = UIView()
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .caption2
        titleLabel.textColor = .textSecondary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let countLabel = UILabel()
        countLabel.text = "\(count)"
        countLabel.font = .caption1
        countLabel.textColor = color
        countLabel.textAlignment = .center
        countLabel.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(titleLabel)
        containerView.addSubview(countLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            
            countLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
            countLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            countLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
        
        statusStackView.addArrangedSubview(containerView)
    }
}

class InventoryItemCell: UITableViewCell {
    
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
    
    private lazy var brandLabel: UILabel = {
        let label = UILabel()
        label.font = .caption1
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var quantityLabel: UILabel = {
        let label = UILabel()
        label.font = .listItemSubtitle
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.font = .caption2
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var progressView: UIProgressView = {
        let progressView = UIProgressView(progressViewStyle: .default)
        progressView.translatesAutoresizingMaskIntoConstraints = false
        return progressView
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
        contentView.addSubview(iconLabel)
        contentView.addSubview(nameLabel)
        contentView.addSubview(brandLabel)
        contentView.addSubview(quantityLabel)
        contentView.addSubview(statusLabel)
        contentView.addSubview(progressView)
        
        NSLayoutConstraint.activate([
            iconLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconLabel.widthAnchor.constraint(equalToConstant: 40),
            
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            nameLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: statusLabel.leadingAnchor, constant: -8),
            
            brandLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 2),
            brandLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 12),
            brandLabel.trailingAnchor.constraint(lessThanOrEqualTo: statusLabel.leadingAnchor, constant: -8),
            
            quantityLabel.topAnchor.constraint(equalTo: brandLabel.bottomAnchor, constant: 2),
            quantityLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 12),
            quantityLabel.trailingAnchor.constraint(lessThanOrEqualTo: statusLabel.leadingAnchor, constant: -8),
            
            progressView.topAnchor.constraint(equalTo: quantityLabel.bottomAnchor, constant: 4),
            progressView.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 12),
            progressView.trailingAnchor.constraint(equalTo: statusLabel.leadingAnchor, constant: -8),
            progressView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            
            statusLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            statusLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            statusLabel.widthAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    func configure(with item: InventoryItem) {
        iconLabel.text = item.ingredient.categoryIcon
        nameLabel.text = item.ingredient.name
        brandLabel.text = item.brand ?? "未设置品牌"
        quantityLabel.text = "剩余: \(item.quantityText)"
        
        statusLabel.text = item.statusDescription
        statusLabel.textColor = item.statusColor
        
        progressView.progress = Float(item.stockPercentage)
        progressView.progressTintColor = item.statusColor
        
        // 设置过期提醒
        if let expiryText = item.expiryText {
            brandLabel.text = expiryText
            brandLabel.textColor = item.statusColor
        }
    }
}

class EmptyStateView: UIView {
    
    private let imageView: UIImageView
    private let titleLabel: UILabel
    private let messageLabel: UILabel
    
    init(image: UIImage?, title: String, message: String) {
        imageView = UIImageView(image: image)
        titleLabel = UILabel()
        messageLabel = UILabel()
        
        super.init(frame: .zero)
        
        setupUI(title: title, message: message)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI(title: String, message: String) {
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .textSecondary
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.text = title
        titleLabel.font = .title2
        titleLabel.textColor = .textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        messageLabel.text = message
        messageLabel.font = .body
        messageLabel.textColor = .textSecondary
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        
        addSubview(imageView)
        addSubview(titleLabel)
        addSubview(messageLabel)
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80),
            
            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            messageLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            messageLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            messageLabel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

// MARK: - Placeholder View Controllers

class AddIngredientViewController: UIViewController {
    weak var coordinator: InventoryCoordinator?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .backgroundColor
        title = "添加材料"
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelTapped)
        )
        
        let label = UILabel()
        label.text = "➕ 添加材料功能开发中..."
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
    
    @objc private func cancelTapped() {
        dismiss(animated: true)
    }
}

class IngredientDetailViewController: UIViewController {
    weak var coordinator: InventoryCoordinator?
    private let item: InventoryItem
    
    init(item: InventoryItem) {
        self.item = item
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .backgroundColor
        title = item.ingredient.name
        
        let label = UILabel()
        label.text = "📝 \(item.ingredient.name) 详情页面开发中..."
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
