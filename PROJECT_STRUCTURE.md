# MixLife iOS 项目结构

## 📁 项目目录结构

```
MixLife/
├── MixLife.xcodeproj
├── MixLife/
│   ├── App/
│   │   ├── AppDelegate.swift
│   │   ├── SceneDelegate.swift
│   │   └── Info.plist
│   │
│   ├── Core/
│   │   ├── Models/
│   │   │   ├── Cocktail.swift
│   │   │   ├── Ingredient.swift
│   │   │   ├── InventoryItem.swift
│   │   │   ├── Recipe.swift
│   │   │   └── User.swift
│   │   │
│   │   ├── Services/
│   │   │   ├── DataManager.swift
│   │   │   ├── NetworkService.swift
│   │   │   ├── RecommendationEngine.swift
│   │   │   ├── InventoryManager.swift
│   │   │   └── NotificationService.swift
│   │   │
│   │   ├── Extensions/
│   │   │   ├── UIColor+Extensions.swift
│   │   │   ├── UIView+Extensions.swift
│   │   │   ├── String+Extensions.swift
│   │   │   └── Date+Extensions.swift
│   │   │
│   │   └── Utilities/
│   │       ├── Constants.swift
│   │       ├── Coordinator.swift
│   │       └── Logger.swift
│   │
│   ├── Features/
│   │   ├── Discover/
│   │   │   ├── ViewModels/
│   │   │   │   ├── DiscoverViewModel.swift
│   │   │   │   └── CocktailDetailViewModel.swift
│   │   │   ├── Views/
│   │   │   │   ├── DiscoverViewController.swift
│   │   │   │   ├── CocktailDetailViewController.swift
│   │   │   │   ├── CocktailCardView.swift
│   │   │   │   └── CategoryCollectionView.swift
│   │   │   └── Coordinators/
│   │   │       └── DiscoverCoordinator.swift
│   │   │
│   │   ├── Inventory/
│   │   │   ├── ViewModels/
│   │   │   │   ├── InventoryViewModel.swift
│   │   │   │   └── AddIngredientViewModel.swift
│   │   │   ├── Views/
│   │   │   │   ├── InventoryViewController.swift
│   │   │   │   ├── AddIngredientViewController.swift
│   │   │   │   ├── IngredientCellView.swift
│   │   │   │   └── InventoryStatsView.swift
│   │   │   └── Coordinators/
│   │   │       └── InventoryCoordinator.swift
│   │   │
│   │   ├── Recommendations/
│   │   │   ├── ViewModels/
│   │   │   │   └── RecommendationsViewModel.swift
│   │   │   ├── Views/
│   │   │   │   ├── RecommendationsViewController.swift
│   │   │   │   ├── RecommendationCardView.swift
│   │   │   │   └── ShoppingListView.swift
│   │   │   └── Coordinators/
│   │   │       └── RecommendationsCoordinator.swift
│   │   │
│   │   ├── Favorites/
│   │   │   ├── ViewModels/
│   │   │   │   └── FavoritesViewModel.swift
│   │   │   ├── Views/
│   │   │   │   ├── FavoritesViewController.swift
│   │   │   │   └── FavoriteCocktailView.swift
│   │   │   └── Coordinators/
│   │   │       └── FavoritesCoordinator.swift
│   │   │
│   │   └── Profile/
│   │       ├── ViewModels/
│   │       │   └── ProfileViewModel.swift
│   │       ├── Views/
│   │       │   ├── ProfileViewController.swift
│   │       │   ├── SettingsViewController.swift
│   │       │   └── StatsView.swift
│   │       └── Coordinators/
│   │           └── ProfileCoordinator.swift
│   │
│   ├── UI/
│   │   ├── Components/
│   │   │   ├── CustomButton.swift
│   │   │   ├── LoadingView.swift
│   │   │   ├── EmptyStateView.swift
│   │   │   ├── SearchBar.swift
│   │   │   └── RatingView.swift
│   │   │
│   │   ├── Styles/
│   │   │   ├── Colors.swift
│   │   │   ├── Fonts.swift
│   │   │   ├── Spacing.swift
│   │   │   └── Animations.swift
│   │   │
│   │   └── Navigation/
│   │       ├── TabBarController.swift
│   │       ├── NavigationController.swift
│   │       └── MainCoordinator.swift
│   │
│   └── Resources/
│       ├── Assets.xcassets/
│       │   ├── AppIcon.appiconset/
│       │   ├── Colors/
│       │   └── Images/
│       ├── Localizable.strings
│       ├── LaunchScreen.storyboard
│       └── cocktails_data.json
│
├── MixLifeTests/
│   ├── ModelTests/
│   ├── ViewModelTests/
│   ├── ServiceTests/
│   └── MockData/
│
├── MixLifeUITests/
│   ├── DiscoverUITests.swift
│   ├── InventoryUITests.swift
│   └── NavigationUITests.swift
│
└── Packages/
    └── Dependencies managed by SPM
```

## 🏗️ 架构说明

### MVVM + Coordinator 架构

#### Model Layer
- **数据模型**: 定义应用的核心数据结构
- **服务层**: 处理数据获取、存储和业务逻辑
- **网络层**: API调用和数据同步

#### View Layer  
- **UIViewController**: 管理视图生命周期
- **Custom Views**: 可复用的UI组件
- **Storyboard/XIB**: 复杂界面布局

#### ViewModel Layer
- **业务逻辑**: 处理用户交互和数据转换
- **状态管理**: 管理视图状态和数据绑定
- **验证逻辑**: 输入验证和错误处理

#### Coordinator Layer
- **导航管理**: 控制页面跳转和流程
- **依赖注入**: 管理对象创建和依赖关系
- **解耦**: 减少视图控制器之间的耦合

## 📦 核心组件说明

### 1. 数据管理
```swift
// Core Data + CloudKit 混合存储
- 本地数据: Core Data (离线支持)
- 云端同步: CloudKit (跨设备同步)
- 缓存策略: 内存缓存 + 磁盘缓存
```

### 2. 网络层
```swift
// Alamofire + 自定义网络层
- API封装: RESTful API调用
- 错误处理: 统一错误处理机制
- 重试机制: 网络失败自动重试
```

### 3. 图片管理
```swift
// Kingfisher 图片加载
- 异步加载: 高性能图片加载
- 缓存管理: 自动缓存和清理
- 占位图: 优雅的加载状态
```

### 4. UI组件
```swift
// SnapKit 约束布局
- 代码布局: 类型安全的约束
- 响应式: 适配不同屏幕尺寸
- 动画支持: 流畅的界面动画
```

## 🔧 开发工具配置

### Xcode 项目设置
```swift
// Build Settings
SWIFT_VERSION = 5.7
iOS_DEPLOYMENT_TARGET = 15.0
ENABLE_BITCODE = NO
SWIFT_COMPILATION_MODE = wholemodule

// Capabilities
- Push Notifications
- Background App Refresh  
- CloudKit
- App Groups
```

### Swift Package Manager 依赖
```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.6.0"),
    .package(url: "https://github.com/onevcat/Kingfisher.git", from: "7.0.0"),
    .package(url: "https://github.com/SnapKit/SnapKit.git", from: "5.6.0"),
    .package(url: "https://github.com/realm/SwiftLint", from: "0.50.0")
]
```

### 代码规范
```swift
// SwiftLint 配置
disabled_rules:
  - trailing_whitespace
  - line_length
opt_in_rules:
  - empty_count
  - force_unwrapping
line_length: 120
```

## 📱 功能模块详解

### 1. 发现模块 (Discover)
- **搜索功能**: 实时搜索鸡尾酒
- **分类浏览**: 按类别筛选
- **详情展示**: 完整的配方信息
- **收藏功能**: 保存喜欢的配方

### 2. 库存模块 (Inventory)  
- **材料管理**: 添加/编辑/删除材料
- **库存跟踪**: 数量和有效期管理
- **分类展示**: 按材料类型分组
- **购买提醒**: 智能补货提醒

### 3. 推荐模块 (Recommendations)
- **智能匹配**: 基于库存推荐
- **购物建议**: 缺失材料提醒
- **趋势分析**: 热门鸡尾酒推荐
- **个性化**: 基于用户偏好

### 4. 收藏模块 (Favorites)
- **收藏管理**: 保存和整理收藏
- **制作记录**: 跟踪制作历史
- **快速访问**: 便捷的收藏访问
- **分享功能**: 社交分享支持

### 5. 个人模块 (Profile)
- **用户统计**: 制作数据统计
- **成就系统**: 解锁成就徽章
- **设置中心**: 个性化设置
- **帮助支持**: 用户帮助和反馈

## 🚀 部署和发布

### 开发环境
- **Xcode 14+**: 最新开发工具
- **iOS Simulator**: 多设备测试
- **TestFlight**: Beta版本测试

### 生产环境
- **App Store**: 正式版本发布
- **Analytics**: 用户行为分析
- **Crash Reporting**: 崩溃监控
- **Performance Monitoring**: 性能监控

---

这个项目结构为MixLife app提供了清晰的代码组织和可扩展的架构基础！
