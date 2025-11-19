# 亲子时间规划师 - 项目上下文 (GEMINI.md)

## 项目概述

这是一个名为"亲子时间规划师"的 iOS 应用，旨在帮助家长高效规划和管理下班后的亲子时光（16:30-24:00）。该应用基于 SwiftUI 和 CoreData 构建，采用 MVVM + Store 模式进行架构设计。

**核心功能包括**：
*   **时间轴视图**：提供一个专注下班后时间的可视化时间轴（16:30-24:00），支持拖拽创建、编辑和移动活动卡片。
*   **活动卡片管理**：用户可以通过拖拽预设模板到时间轴来创建活动，并能对活动进行编辑、标记完成和删除操作。
*   **预设活动模板**：内置常用亲子活动模板（如"作业时间"、"游戏时间"等），并支持用户自定义模板。
*   **智能冲突检测**：通过严格的策略限制活动重叠，确保时间安排的合理性（最多允许两个活动重叠，且只能有一个重叠簇）。
*   **本地数据存储**：使用 CoreData 进行数据持久化，确保用户数据安全地存储在本地。

## 技术架构

*   **开发语言**：Swift
*   **UI框架**：SwiftUI
*   **数据存储**：CoreData
*   **架构模式**：MVVM + Store 模式
*   **最低支持版本**：iOS 17.0+

### 核心模块

*   **模型层 (Models)**
    *   `ActivityPreset`: 定义活动预设模板的数据结构，包含名称、默认时长、颜色等。
    *   `ScheduledActivity`: 定义已安排活动的数据结构，包含具体日期、开始时间、时长、完成状态等。
    *   `EventSeg`: 一个简单的结构体，用于表示活动的时间段（开始分钟和结束分钟），主要用于冲突检测。
    *   `PresetTransfer` 和 `ActivityTransfer`: 用于拖拽操作的数据传输模型。
*   **业务逻辑层 (Services/ViewModels)**
    *   `TimePlannerStore`: 核心状态管理类，负责管理当前日期、预设列表、活动列表，并处理所有与数据交互相关的操作（如创建、更新、删除活动和预设）。
    *   `OverlapPolicy`: 实现冲突检测的核心逻辑，包括最大并发数计算、重叠簇识别以及基于策略的验证。
    *   `BootstrapService`: 负责应用首次启动时注入默认的预设活动模板。
    *   `AppConfig`: 定义应用中的各种常量和配置，如时间范围、时间粒度、UI 尺寸等。
    *   `ColorPalette`: 管理应用中可用的颜色白名单，并提供颜色相关的工具函数。
    *   `DateHelper`: 提供日期处理的便捷方法，如获取当天日期、日期加减、日期格式化等。
    *   `LayoutHelper`: 负责计算活动卡片在时间轴中的布局信息。
    *   `HapticsService`: 提供触觉反馈功能。
*   **视图层 (Views)**
    *   `TimePlannerApp`: 应用入口点，负责初始化 CoreData 容器并设置根视图。
    *   `TimePlannerRootBootstrapView`: 用于在应用启动时将 `ModelContext` 注入环境，并初始化 `TimePlannerStore`。
    *   `TimePlannerRootView`: 应用的主根视图，整合了时间轴和预设卡片侧栏。
    *   `TimelineView`: 实现时间轴的可视化部分，包括时间刻度和活动卡片的渲染。
    *   `ActivityCardView`: 渲染单个活动卡片，并处理其交互（如拖拽、点击完成）。
    *   `CardSidebar`: 显示预设活动模板的侧栏。
    *   `AddPresetSheet`: 添加预设活动模板的表单视图。
    *   `CardEditorSheet`: 编辑已安排活动的表单视图。
    *   `PresetEditorSheet`: 编辑预设活动模板的表单视图。

### 数据流

应用采用单向数据流设计：
1.  用户在 `View` 中触发操作（如拖拽创建活动）。
2.  `View` 调用 `TimePlannerStore` 中的方法。
3.  `Store` 与 `CoreData` 进行交互，更新数据模型。
4.  `CoreData` 数据变更后，通过 `@Published` 属性通知 `Store` 更新其状态。
5.  `View` 监听到 `Store` 状态变更后，自动刷新 UI。

## 开发与运行

### 项目结构

```
DailyPlanner/
├── App/                  # 应用入口和启动配置
├── Assets.xcassets/      # 应用图标和图片资源
├── Models/               # 数据模型定义
├── Services/             # 业务逻辑和工具类
├── ViewModels/           # 状态管理（主要是 TimePlannerStore）
├── Views/                # 所有 SwiftUI 视图
```

### 构建和运行

1.  使用 Xcode 打开 `DailyPlanner.xcodeproj` 项目文件。
2.  选择一个合适的模拟器或连接的 iOS 设备（需 iOS 17.0+）。
3.  点击 Xcode 的 `Run` 按钮（或按 `Cmd+R`）构建并运行应用。

### 代码规范与约定

*   **SwiftUI 优先**：UI 构建完全基于 SwiftUI。
*   **CoreData 管理**：所有数据持久化操作通过 CoreData 框架完成。
*   **MVVM + Store**：`View` 负责 UI 渲染，`ViewModel` (`TimePlannerStore`) 负责状态管理和业务逻辑，`Model` (`ActivityPreset`, `ScheduledActivity`) 代表数据。
*   **响应式更新**：大量使用 `@State`, `@Binding`, `@ObservedObject`, `@Published` 等属性包装器实现 UI 的自动更新。
*   **依赖注入**：通过 `@Environment` 获取 `ModelContext`，通过 `init` 或 `@StateObject` 注入 `TimePlannerStore`。