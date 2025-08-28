# 每日回顾功能 - 子任务拆解

将 `FEATURE_DailyReview.md` 中描述的需求细化并拆解为一系列可实现的子任务，以便于开发和跟踪。

## 子任务列表

### 1. 数据模型扩展 (Model Extension)
- **任务 1.1**: 在 `ScheduledActivity` Core Data 模型中添加 `completionTime: Date?` 属性。
    - **说明**: 用于存储活动实际完成的时间。
    - **操作**:
        - 在 `.xcdatamodeld` 文件中修改 `ScheduledActivity` 实体，添加新的可选属性 `completionTime`，类型为 `Date`。
        - 重新生成 Core Data 支持文件。

### 2. 业务逻辑层 (Service/Store Logic)
- **任务 2.1**: 修改 `TimePlannerStore.toggleCompleted` 方法。
    - **说明**: 在切换活动完成状态时，如果活动变为“完成”，则记录当前时间作为 `completionTime`。
    - **操作**:
        - 在 `toggleCompleted` 方法中，当 `act.completed` 为 `true` 时，设置 `act.completionTime = Date()`。
- **任务 2.2**: 在 `TimePlannerStore` 中添加检测全天任务完成的逻辑。
    - **说明**: 监听活动状态变化，并判断当天所有活动是否均已标记为“完成”。
    - **操作**:
        - 可以在 `toggleCompleted` 方法成功保存后，调用一个新方法 `checkAllActivitiesCompleted()`。
        - `checkAllActivitiesCompleted()` 方法遍历 `activities` 数组，检查是否所有 `completed` 都为 `true` 且 `activities` 数组不为空。
        - 如果条件满足，则触发下一步的回顾流程（例如，调用一个代理方法或发送通知）。

### 3. 回顾数据生成 (Data Aggregation)
- **任务 3.1**: 创建一个独立的 Swift 文件 (例如 `DailyReviewService.swift`) 或在 `TimePlannerStore` 内部实现生成回顾数据的功能。
    - **说明**: 当检测到所有任务完成时，收集所需数据并生成 Markdown 报告。
    - **操作**:
        - 定义一个方法 `generateDailyReviewMarkdown(for date: Date, activities: [ScheduledActivity]) -> String`。
        - 该方法将传入的活动列表和日期转换为结构化的 Markdown 字符串。
        - Markdown 应包含：
            - 日期标题。
            - 每个活动的条目，列出内容、计划时间、实际完成时间。
            - （可选）一天的总开始时间和睡觉时间（如果应用有相关记录）。
        - 生成的 Markdown 字符串可以保存到一个临时文件或直接用于下一步。

### 4. 大模型 API 调用 (API Integration)
- **任务 4.1**: 集成大模型 API 调用功能。
    - **说明**: 将生成的 Markdown 内容发送到指定的 AI API (如 DeepSeek) 进行分析。
    - **操作**:
        - 创建一个网络服务类或方法（例如 `AIService.swift`）。
        - 该服务需要：
            - 一个配置好的 API 端点和认证方式（如 API Key）。
            - 一个方法 `fetchEncouragement(for markdownContent: String, completion: @escaping (Result<String, Error>) -> Void)`。
            - 构造一个符合 API 要求的请求体，包含 Markdown 内容和提示词。
            - 发送 `POST` 请求。
            - 解析返回的 JSON，提取 AI 生成的鼓励语。
- **任务 4.2**: 设计和实现提示词 (Prompt)。
    - **说明**: 定义发送给大模型的指令，以确保输出符合要求。
    - **操作**:
        - 在 `AIService` 或相关配置文件中定义一个常量字符串作为提示词。
        - 提示词应明确包含：
            - 角色设定（例如：“你是一位专业的儿童情绪鼓励师”）。
            - 任务（例如：“请分析以下孩子一天的活动安排与实际完成情况”）。
            - 输出要求（例如：“请用孩子能理解的语言，总结出 2-3 句话的鼓励语，强调做得好的地方，内容要积极、具体，旨在让孩子感受到被认可和激励”）。

### 5. UI 展示 (User Interface)
- **任务 5.1**: 创建一个展示鼓励语的 UI 组件。
    - **说明**: 当从大模型 API 成功获取鼓励语后，以友好的方式展示给用户。
    - **操作**:
        - 可以是一个简单的 `SwiftUI` 视图（例如 `EncouragementView`）。
        - 该视图接收一个字符串（鼓励语）作为参数。
        - 设计应温馨、友好，可能包含一个图标或插画。
        - 在 `TimePlannerStore` 检测到所有任务完成并成功获取鼓励语后，通过 `@Published` 变量或 `sheet` 将此视图呈现给用户。

### 6. 错误处理与用户体验 (Error Handling & UX)
- **任务 6.1**: 实现网络请求和 API 调用的错误处理。
    - **说明**: 确保在无网络或 API 返回错误时，应用不会崩溃，并能给予用户适当的提示。
    - **操作**:
        - 在 `AIService` 中，`fetchEncouragement` 方法的 `completion` 回调应能处理 `.failure` 情况。
        - 在调用 `AIService` 的地方（例如 `TimePlannerStore`），根据错误类型显示不同的提示（如“网络似乎有些问题，请稍后再试”或“暂时无法获取鼓励语”）。
- **任务 6.2**: 添加加载状态指示。
    - **说明**: 在调用 API 获取鼓励语期间，提供视觉反馈，告知用户正在进行操作。
    - **操作**:
        - 可以在展示鼓励语的 UI 流程中加入一个加载指示器（如 `ProgressView`）。