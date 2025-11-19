import Foundation
import SwiftUI

/// 内嵌的本地化字典 - 临时解决方案，确保语言切换立即生效
class EmbeddedLocalizationService: ObservableObject {
    static let shared = EmbeddedLocalizationService()
    
    @Published var currentLanguage: LocalizationService.SupportedLanguage = .simplifiedChinese
    
    private init() {
        // 从 UserDefaults 加载保存的语言设置
        if let saved = UserDefaults.standard.string(forKey: "selectedLanguage"),
           let language = LocalizationService.SupportedLanguage(rawValue: saved) {
            currentLanguage = language
        }
    }
    
    /// 本地化字典 - 包含所有支持的语言
    private let localizations: [LocalizationService.SupportedLanguage: [String: String]] = [
        .simplifiedChinese: [
            // App 基本信息
            "app_title": "亲子时间规划师",
            "app_description": "帮助家长合理规划亲子时间",
            
            // 通用操作
            "ok": "确定",
            "cancel": "取消",
            "save": "保存",
            "delete": "删除",
            "edit": "编辑",
            "add": "添加",
            "done": "完成",
            "close": "关闭",
            "back": "返回",
            
            // 导航与界面
            "help": "帮助",
            "about": "关于",
            "settings": "设置",
            "language": "语言",
            "choose_date": "选择日期",
            
            // 活动管理
            "activity": "活动",
            "preset": "预设",
            "create_activity": "创建活动",
            "edit_activity": "编辑活动",
            "delete_activity": "删除活动",
            "activity_name": "活动名称",
            
            // 预设管理
            "create_preset": "创建预设",
            "edit_preset": "编辑预设",
            "delete_preset": "删除预设",
            "preset_name": "预设名称",
            
            // 冲突检测
            "conflict_status": "冲突进行中",
            
            // 时间相关
            "time": "时间",
            "duration": "时长",
            "start_time": "开始时间",
            "end_time": "结束时间",
            "minutes": "分钟",
            "hours": "小时",
            "bedtime": "睡觉时间",
            
            // 界面标签
            "preset_cards": "预设卡片",
            "basic_info": "基本信息",
            "color": "颜色",
            "name": "名称",
            "add_card": "添加卡片",
            "exit_edit_mode": "退出编辑模式",
            "enter_edit_mode": "进入编辑模式",
            "delete_preset_title": "删除预设 %@",
            
            // 编辑界面
            "activity_name_hint": "活动名称（1..10 字）",
            "preset_name_hint": "预设名称",
            "save_as_preset": "保存预设",
            "confirm_delete_activity": "确认删除该活动？",
            "confirm_delete_preset": "确认删除该预设？",
            
            // 错误消息
            "error": "错误",
            "error_field_invalid": "字段无效，无法保存",
            "error_save_preset_failed": "保存预设失败",
            "error_preset_name_empty": "预设名称不能为空",
            "error_preset_name_too_long": "预设名称不能超过10个字符",
            "error_select_valid_color": "请选择有效的颜色",
            "error_duration_range": "时长必须在 %d 到 %d 分钟之间",
            
            // 帮助界面
            "help_title": "使用帮助",
            "help_guide_title": "使用指南",
            "help_core_features": "核心功能",
            "help_operation_guide": "操作指南",
            "help_preset_management": "预设管理",
            
            // 核心功能
            "help_timeline_view": "时间轴视图",
            "help_timeline_view_desc": "应用专注于下班后的时间规划（16:30-24:00），提供直观的时间轴视图来规划活动。",
            "help_activity_cards": "活动卡片",
            "help_activity_cards_desc": "通过拖拽预设模板到时间轴创建活动卡片，可以轻松管理各种亲子活动。",
            "help_preset_templates": "预设模板",
            "help_preset_templates_desc": "应用内置常用亲子活动模板，也可以创建自定义模板来提高规划效率。",
            "help_smart_conflict": "智能冲突检测",
            "help_smart_conflict_desc": "系统会自动检测时间冲突，确保合理安排亲子活动时间。",
            
            // 操作步骤
            "help_step_create": "创建活动",
            "help_step_create_desc": "从左侧预设卡片区域拖拽模板到时间轴来创建活动。",
            "help_step_edit": "编辑活动",
            "help_step_edit_desc": "点击时间轴上的活动卡片可以编辑活动详情，包括名称、时间、颜色等。",
            "help_step_move": "移动活动",
            "help_step_move_desc": "长按活动卡片可以拖拽移动到其他时间段。",
            "help_step_complete": "完成活动",
            "help_step_complete_desc": "点击活动卡片右上角的圆圈图标可以标记活动为已完成。",
            "help_step_delete": "删除活动",
            "help_step_delete_desc": "进入编辑模式后，点击活动卡片左上角的删除按钮可以删除活动。",
            
            // 预设管理步骤
            "help_step_add_preset": "添加预设",
            "help_step_add_preset_desc": "点击预设卡片区域右上角的加号按钮可以添加新的预设模板。",
            "help_step_edit_preset": "编辑预设",
            "help_step_edit_preset_desc": "进入编辑模式后，点击预设卡片左上角的编辑按钮可以修改预设。",
            "help_step_delete_preset": "删除预设",
            "help_step_delete_preset_desc": "进入编辑模式后，点击预设卡片左上角的删除按钮可以删除预设。",
            
            // 旧的帮助界面（保留兼容）
            "help_drag_drop": "拖放操作",
            "help_drag_drop_desc": "从左侧预设区拖拽活动到时间轴来创建活动",
            "help_edit_activity": "编辑活动",
            "help_edit_activity_desc": "点击活动卡片可以编辑内容",
            "help_conflict_rules": "冲突规则",
            "help_conflict_rules_desc": "最多允许2个活动重叠，且只能有一个重叠区域",
            "help_time_snap": "时间对齐",
            "help_time_snap_desc": "所有活动会自动对齐到5分钟网格",
            
            // 默认预设活动
            "preset_homework": "作业时间",
            "preset_game": "游戏时间",
            "preset_reading": "阅读时间",
            "preset_outdoor": "户外活动",
            "preset_bedtime_story": "睡前故事",
            "preset_bath_time": "洗澡时间",
            "preset_dinner": "晚餐时间",
            "preset_study": "学习时间",
            
            // 关于页面
            "about_title": "关于亲子时间规划师",
            "about_version": "版本",
            "about_description": "专为家庭设计的时间管理应用，帮助家长合理规划下班后的亲子时光",
            "about_developer": "开发者",
            "about_contact": "联系方式",
            "about_privacy": "隐私政策",
            "about_eula": "用户协议",
            "legal_information": "法律信息",
            "build": "构建版本",
            "license_agreement": "许可协议",
            "copyright": "© 2025 [广州优美科技有限公司]. 保留所有权利。",
            
            // EULA 内容
            "eula_title": "最终用户许可协议",
            "eula_authorization": "授权",
            "eula_authorization_content": "本应用通过 App Store 授权给您使用，受标准的 App Store 条款和本协议的约束。",
            "eula_restrictions": "使用限制",
            "eula_restrictions_intro": "您不得：",
            "eula_restriction_1": "• 反向工程、反编译或尝试获取应用源代码",
            "eula_restriction_2": "• 修改、改编或创建应用的衡生作品",
            "eula_restriction_3": "• 出售、出租或以其他方式转让应用",
            "eula_disclaimer": "免责声明",
            "eula_disclaimer_content": "应用按\"现状\"提供，不提供任何形式的保证。开发者不对因使用或无法使用应用而造成的任何损害负责。",
            "eula_intellectual_property": "知识产权",
            "eula_intellectual_property_content": "应用的所有权利、所有权和利益均归开发者所有。",
            "eula_governing_law": "法律适用",
            "eula_governing_law_content": "本协议受中国法律管辖。",
            
            // 隐私政策内容
            "privacy_title": "隐私政策",
            "privacy_info_collection": "信息收集",
            "privacy_info_collection_content": "亲子时间规划师不会收集、存储或传输任何个人身份信息。所有数据都安全地存储在用户的设备上。",
            "privacy_data_usage": "数据使用",
            "privacy_data_usage_content": "应用使用的所有数据都仅用于提供核心功能，不会与任何第三方共享。",
            "privacy_data_security": "数据安全",
            "privacy_data_security_content": "我们采取适当的安全措施保护用户数据，但由于数据存储在本地设备上，数据安全主要依赖于设备的安全性。",
            "privacy_permissions": "权限",
            "privacy_permissions_content": "本应用不请求任何特殊权限。",
            "privacy_contact": "联系我们",
            "privacy_contact_content": "如对本隐私政策有任何疑问，请通过 support@dailyplanner.com 与我们联系。",
        ],
        
        .english: [
            // App Basic Info
            "app_title": "Daily Planner",
            "app_description": "Help parents plan quality parent-child time",
            
            // Common Actions
            "ok": "OK",
            "cancel": "Cancel",
            "save": "Save",
            "delete": "Delete",
            "edit": "Edit",
            "add": "Add",
            "done": "Done",
            "close": "Close",
            "back": "Back",
            
            // Navigation & Interface
            "help": "Help",
            "about": "About",
            "settings": "Settings",
            "language": "Language",
            "choose_date": "Choose Date",
            
            // Activity Management
            "activity": "Activity",
            "preset": "Preset",
            "create_activity": "Create Activity",
            "edit_activity": "Edit Activity",
            "delete_activity": "Delete Activity",
            "activity_name": "Activity Name",
            
            // Preset Management
            "create_preset": "Create Preset",
            "edit_preset": "Edit Preset",
            "delete_preset": "Delete Preset",
            "preset_name": "Preset Name",
            
            // Conflict Detection
            "conflict_status": "Conflicts Active",
            
            // Time Related
            "time": "Time",
            "duration": "Duration",
            "start_time": "Start Time",
            "end_time": "End Time",
            "minutes": "minutes",
            "hours": "hours",
            "bedtime": "Bedtime",
            
            // Interface Labels
            "preset_cards": "Preset Cards",
            "basic_info": "Basic Info",
            "color": "Color",
            "name": "Name",
            "add_card": "Add Card",
            "exit_edit_mode": "Exit Edit Mode",
            "enter_edit_mode": "Enter Edit Mode",
            "delete_preset_title": "Delete Preset %@",
            
            // Edit Interface
            "activity_name_hint": "Activity Name (1-10 chars)",
            "preset_name_hint": "Preset Name",
            "save_as_preset": "Save as Preset",
            "confirm_delete_activity": "Confirm delete this activity?",
            "confirm_delete_preset": "Confirm delete this preset?",
            
            // Error Messages
            "error": "Error",
            "error_field_invalid": "Invalid fields, cannot save",
            "error_save_preset_failed": "Failed to save preset",
            "error_preset_name_empty": "Preset name cannot be empty",
            "error_preset_name_too_long": "Preset name cannot exceed 10 characters",
            "error_select_valid_color": "Please select a valid color",
            "error_duration_range": "Duration must be between %d and %d minutes",
            
            // Help Interface
            "help_title": "Help",
            "help_guide_title": "User Guide",
            "help_core_features": "Core Features",
            "help_operation_guide": "Operation Guide",
            "help_preset_management": "Preset Management",
            
            // Core Features
            "help_timeline_view": "Timeline View",
            "help_timeline_view_desc": "The app focuses on after-work time planning (16:30-24:00), providing an intuitive timeline view for activity planning.",
            "help_activity_cards": "Activity Cards",
            "help_activity_cards_desc": "Create activity cards by dragging preset templates to the timeline, easily managing various parent-child activities.",
            "help_preset_templates": "Preset Templates",
            "help_preset_templates_desc": "Built-in common parent-child activity templates, with ability to create custom templates for improved planning efficiency.",
            "help_smart_conflict": "Smart Conflict Detection",
            "help_smart_conflict_desc": "The system automatically detects time conflicts to ensure reasonable parent-child activity scheduling.",
            
            // Operation Steps
            "help_step_create": "Create Activity",
            "help_step_create_desc": "Drag templates from the left preset card area to the timeline to create activities.",
            "help_step_edit": "Edit Activity",
            "help_step_edit_desc": "Tap activity cards on the timeline to edit details including name, time, and color.",
            "help_step_move": "Move Activity",
            "help_step_move_desc": "Long press activity cards to drag and move to other time slots.",
            "help_step_complete": "Complete Activity",
            "help_step_complete_desc": "Tap the circle icon in the top right corner of activity cards to mark as completed.",
            "help_step_delete": "Delete Activity",
            "help_step_delete_desc": "In edit mode, tap the delete button in the top left corner of activity cards to delete.",
            
            // Preset Management Steps
            "help_step_add_preset": "Add Preset",
            "help_step_add_preset_desc": "Tap the plus button in the top right corner of the preset card area to add new preset templates.",
            "help_step_edit_preset": "Edit Preset",
            "help_step_edit_preset_desc": "In edit mode, tap the edit button in the top left corner of preset cards to modify.",
            "help_step_delete_preset": "Delete Preset",
            "help_step_delete_preset_desc": "In edit mode, tap the delete button in the top left corner of preset cards to delete.",
            
            // Old help interface (keep for compatibility)
            "help_drag_drop": "Drag & Drop",
            "help_drag_drop_desc": "Drag presets from sidebar to timeline to create activities",
            "help_edit_activity": "Edit Activity",
            "help_edit_activity_desc": "Tap activity cards to edit their content",
            "help_conflict_rules": "Conflict Rules",
            "help_conflict_rules_desc": "Maximum 2 overlapping activities, only one overlap cluster allowed",
            "help_time_snap": "Time Alignment",
            "help_time_snap_desc": "All activities automatically snap to 5-minute grid",
            
            // Default Preset Activities
            "preset_homework": "Homework",
            "preset_game": "Game Time",
            "preset_reading": "Reading",
            "preset_outdoor": "Outdoor Activity",
            "preset_bedtime_story": "Bedtime Story",
            "preset_bath_time": "Bath Time",
            "preset_dinner": "Dinner Time",
            "preset_study": "Study Time",
            
            // About Page
            "about_title": "About Daily Planner",
            "about_version": "Version",
            "about_description": "A time management app designed for families to help parents plan quality after-work parent-child time",
            "about_developer": "Developer",
            "about_contact": "Contact",
            "about_privacy": "Privacy Policy",
            "about_eula": "End User License Agreement",
            "legal_information": "Legal Information",
            "build": "Build",
            "license_agreement": "License Agreement",
            "copyright": "© 2025 [Guangzhou YouMay Technology Co., Ltd.]. All rights reserved.",
            
            // EULA Content
            "eula_title": "End User License Agreement",
            "eula_authorization": "License",
            "eula_authorization_content": "This application is licensed to you through the App Store, subject to the standard App Store terms and this agreement.",
            "eula_restrictions": "Usage Restrictions",
            "eula_restrictions_intro": "You may not:",
            "eula_restriction_1": "• Reverse engineer, decompile, or attempt to derive the source code of the application",
            "eula_restriction_2": "• Modify, adapt, or create derivative works of the application",
            "eula_restriction_3": "• Sell, rent, or otherwise transfer the application",
            "eula_disclaimer": "Disclaimer",
            "eula_disclaimer_content": "The application is provided \"as is\" without warranty of any kind. The developer is not responsible for any damages caused by the use or inability to use the application.",
            "eula_intellectual_property": "Intellectual Property",
            "eula_intellectual_property_content": "All rights, title, and interest in the application belong to the developer.",
            "eula_governing_law": "Governing Law",
            "eula_governing_law_content": "This agreement is governed by Chinese law.",
            
            // Privacy Policy Content
            "privacy_title": "Privacy Policy",
            "privacy_info_collection": "Information Collection",
            "privacy_info_collection_content": "Daily Planner does not collect, store, or transmit any personal information. All data is securely stored on the user's device.",
            "privacy_data_usage": "Data Usage",
            "privacy_data_usage_content": "All data used by the application is solely for providing core functionality and is not shared with any third parties.",
            "privacy_data_security": "Data Security",
            "privacy_data_security_content": "We take appropriate security measures to protect user data, but since data is stored locally on the device, data security primarily depends on device security.",
            "privacy_permissions": "Permissions",
            "privacy_permissions_content": "This application does not request any special permissions.",
            "privacy_contact": "Contact Us",
            "privacy_contact_content": "If you have any questions about this privacy policy, please contact us at support@dailyplanner.com.",
        ],
        
        .japanese: [
            // App Basic Info
            "app_title": "ファミリー時間プランナー",
            "app_description": "親子の時間を効率的に計画する",
            
            // Common Actions
            "ok": "OK",
            "cancel": "キャンセル",
            "save": "保存",
            "delete": "削除",
            "edit": "編集",
            "add": "追加",
            "done": "完了",
            "close": "閉じる",
            "back": "戻る",
            
            // Navigation & Interface
            "help": "ヘルプ",
            "about": "概要",
            "settings": "設定",
            "language": "言語",
            "choose_date": "日付を選択",
            
            // Activity Management
            "activity": "アクティビティ",
            "preset": "プリセット",
            "create_activity": "アクティビティ作成",
            "edit_activity": "アクティビティ編集",
            "delete_activity": "アクティビティ削除",
            "activity_name": "アクティビティ名",
            
            // Preset Management
            "create_preset": "プリセット作成",
            "edit_preset": "プリセット編集",
            "delete_preset": "プリセット削除",
            "preset_name": "プリセット名",
            
            // Conflict Detection
            "conflict_status": "競合が発生中",
            
            // Time Related
            "time": "時刻",
            "duration": "時間",
            "start_time": "開始時刻",
            "end_time": "終了時刻",
            "minutes": "分",
            "hours": "時間",
            "bedtime": "就寝時間",
            
            // Interface Labels
            "preset_cards": "プリセットカード",
            "basic_info": "基本情報",
            "color": "色",
            "name": "名前",
            "add_card": "カード追加",
            "exit_edit_mode": "編集モード終了",
            "enter_edit_mode": "編集モード開始",
            "delete_preset_title": "プリセット %@ を削除",
            
            // Edit Interface
            "activity_name_hint": "アクティビティ名（1-10文字）",
            "preset_name_hint": "プリセット名",
            "save_as_preset": "プリセットとして保存",
            "confirm_delete_activity": "このアクティビティを削除しますか？",
            "confirm_delete_preset": "このプリセットを削除しますか？",
            
            // Error Messages
            "error": "エラー",
            "error_field_invalid": "フィールドが無効です、保存できません",
            "error_save_preset_failed": "プリセットの保存に失敗しました",
            "error_preset_name_empty": "プリセット名が空です",
            "error_preset_name_too_long": "プリセット名は10文字以内で入力してください",
            "error_select_valid_color": "有効な色を選択してください",
            "error_duration_range": "時間は%d分から%d分の間で設定してください",
            
            // Help Interface
            "help_title": "ヘルプ",
            "help_guide_title": "使用ガイド",
            "help_core_features": "コア機能",
            "help_operation_guide": "操作ガイド",
            "help_preset_management": "プリセット管理",
            
            // Core Features
            "help_timeline_view": "タイムラインビュー",
            "help_timeline_view_desc": "アプリは仕事後の時間計画（16:30-24:00）に焦点を当て、直感的なタイムラインビューを提供します。",
            "help_activity_cards": "アクティビティカード",
            "help_activity_cards_desc": "プリセットテンプレートをタイムラインにドラッグしてアクティビティカードを作成し、親子活動を簡単に管理できます。",
            "help_preset_templates": "プリセットテンプレート",
            "help_preset_templates_desc": "一般的な親子活動テンプレートを内蔵し、カスタムテンプレートの作成も可能で計画効率を向上させます。",
            "help_smart_conflict": "スマート競合検出",
            "help_smart_conflict_desc": "システムが時間の競合を自動的に検出し、親子活動の合理的なスケジューリングを保証します。",
            
            // Operation Steps
            "help_step_create": "アクティビティ作成",
            "help_step_create_desc": "左側のプリセットカードエリアからテンプレートをタイムラインにドラッグしてアクティビティを作成します。",
            "help_step_edit": "アクティビティ編集",
            "help_step_edit_desc": "タイムライン上のアクティビティカードをタップして、名前、時間、色などの詳細を編集します。",
            "help_step_move": "アクティビティ移動",
            "help_step_move_desc": "アクティビティカードを長押ししてドラッグし、他の時間帯に移動します。",
            "help_step_complete": "アクティビティ完了",
            "help_step_complete_desc": "アクティビティカードの右上隅の円アイコンをタップして完了とマークします。",
            "help_step_delete": "アクティビティ削除",
            "help_step_delete_desc": "編集モードで、アクティビティカードの左上隅の削除ボタンをタップして削除します。",
            
            // Preset Management Steps
            "help_step_add_preset": "プリセット追加",
            "help_step_add_preset_desc": "プリセットカードエリアの右上隅のプラスボタンをタップして新しいプリセットテンプレートを追加します。",
            "help_step_edit_preset": "プリセット編集",
            "help_step_edit_preset_desc": "編集モードで、プリセットカードの左上隅の編集ボタンをタップして修正します。",
            "help_step_delete_preset": "プリセット削除",
            "help_step_delete_preset_desc": "編集モードで、プリセットカードの左上隅の削除ボタンをタップして削除します。",
            
            // Old help interface (keep for compatibility)
            "help_drag_drop": "ドラッグ＆ドロップ",
            "help_drag_drop_desc": "左のプリセットをタイムラインにドラッグしてアクティビティを作成",
            "help_edit_activity": "アクティビティ編集",
            "help_edit_activity_desc": "アクティビティカードをタップして内容を編集",
            "help_conflict_rules": "競合ルール",
            "help_conflict_rules_desc": "最大2つのアクティビティが重複可能、重複クラスターは1つまで",
            "help_time_snap": "時間の調整",
            "help_time_snap_desc": "すべてのアクティビティは自動的に5分間隔に調整されます",
            
            // Default Preset Activities
            "preset_homework": "宿題時間",
            "preset_game": "遊び時間",
            "preset_reading": "読書時間",
            "preset_outdoor": "外遊び",
            "preset_bedtime_story": "寝る前の読み聞かせ",
            "preset_bath_time": "お風呂時間",
            "preset_dinner": "夕食時間",
            "preset_study": "勉強時間",
            
            // About Page
            "about_title": "ファミリー時間プランナーについて",
            "about_version": "バージョン",
            "about_description": "家族向けの時間管理アプリ、親が仕事後の親子時間を計画するのを支援",
            "about_developer": "開発者",
            "about_contact": "連絡先",
            "about_privacy": "プライバシーポリシー",
            "about_eula": "利用規約",
            "legal_information": "法的情報",
            "build": "ビルド",
            "license_agreement": "ライセンス契約",
            "copyright": "© 2025 [广州優美科技有限公司]. すべての権利保留。",
            
            // EULA コンテンツ
            "eula_title": "エンドユーザー使用許諾契約",
            "eula_authorization": "ライセンス",
            "eula_authorization_content": "本アプリはApp Storeを通じてライセンスされ、標準のApp Store規約および本契約に従います。",
            "eula_restrictions": "使用制限",
            "eula_restrictions_intro": "次の行為は禁止されています：",
            "eula_restriction_1": "• 逆アセンブル、逆コンパイル、またはソースコードの解析を試みること",
            "eula_restriction_2": "• アプリの改変、適応、または派生物の作成",
            "eula_restriction_3": "• アプリの販売、賃貸、またはその他の譲渡",
            "eula_disclaimer": "免責事項",
            "eula_disclaimer_content": "本アプリは\"現状有姿\"で提供され、いかなる保証も行いません。アプリの使用または使用不能に起因する損害について開発者は責任を負いません。",
            "eula_intellectual_property": "知的財産",
            "eula_intellectual_property_content": "アプリに関する一切の権利・権原・利益は開発者に帰属します。",
            "eula_governing_law": "準拠法",
            "eula_governing_law_content": "本契約は中華人民共和国の法律に準拠します。",
            
            // プライバシーポリシー
            "privacy_title": "プライバシーポリシー",
            "privacy_info_collection": "情報の収集",
            "privacy_info_collection_content": "ファミリー時間プランナーは個人情報を収集・保存・送信しません。すべてのデータはユーザーの端末に安全に保存されます。",
            "privacy_data_usage": "データの利用",
            "privacy_data_usage_content": "本アプリで使用されるデータはコア機能の提供のみに用いられ、第三者と共有されることはありません。",
            "privacy_data_security": "データの安全",
            "privacy_data_security_content": "適切なセキュリティ対策を講じますが、データは端末に保存されるため、その安全性は端末のセキュリティに依存します。",
            "privacy_permissions": "権限",
            "privacy_permissions_content": "本アプリは特別な権限を要求しません。",
            "privacy_contact": "お問い合わせ",
            "privacy_contact_content": "本ポリシーに関するお問い合わせは support@dailyplanner.com までご連絡ください。",
        ],
        
        .korean: [
            // App Basic Info
            "app_title": "가족 시간 플래너",
            "app_description": "부모가 자녀와의 시간을 효율적으로 계획할 수 있도록 도움",
            
            // Common Actions
            "ok": "확인",
            "cancel": "취소",
            "save": "저장",
            "delete": "삭제",
            "edit": "편집",
            "add": "추가",
            "done": "완료",
            "close": "닫기",
            "back": "뒤로",
            
            // Navigation & Interface
            "help": "도움말",
            "about": "정보",
            "settings": "설정",
            "language": "언어",
            "choose_date": "날짜 선택",
            
            // Activity Management
            "activity": "활동",
            "preset": "프리셋",
            "create_activity": "활동 만들기",
            "edit_activity": "활동 편집",
            "delete_activity": "활동 삭제",
            "activity_name": "활동 이름",
            
            // Preset Management
            "create_preset": "프리셋 만들기",
            "edit_preset": "프리셋 편집",
            "delete_preset": "프리셋 삭제",
            "preset_name": "프리셋 이름",
            
            // Conflict Detection
            "conflict_status": "충돌 진행 중",
            
            // Time Related
            "time": "시간",
            "duration": "소요 시간",
            "start_time": "시작 시간",
            "end_time": "종료 시간",
            "minutes": "분",
            "hours": "시간",
            "bedtime": "취침 시간",
            
            // Interface Labels
            "preset_cards": "프리셋 카드",
            "basic_info": "기본 정보",
            "color": "색상",
            "name": "이름",
            "add_card": "카드 추가",
            "exit_edit_mode": "편집 모드 나가기",
            "enter_edit_mode": "편집 모드 시작",
            "delete_preset_title": "프리셋 %@ 삭제",
            
            // Edit Interface
            "activity_name_hint": "활동 이름 (1-10자)",
            "preset_name_hint": "프리셋 이름",
            "save_as_preset": "프리셋으로 저장",
            "confirm_delete_activity": "이 활동을 삭제하시겠습니까?",
            "confirm_delete_preset": "이 프리셋을 삭제하시겠습니까?",
            
            // Error Messages
            "error": "오류",
            "error_field_invalid": "필드가 유효하지 않습니다. 저장할 수 없습니다",
            "error_save_preset_failed": "프리셋 저장에 실패했습니다",
            "error_preset_name_empty": "프리셋 이름이 비어있습니다",
            "error_preset_name_too_long": "프리셋 이름은 10자를 초과할 수 없습니다",
            "error_select_valid_color": "유효한 색상을 선택하세요",
            "error_duration_range": "소요 시간은 %d분에서 %d분 사이여야 합니다",
            
            // Help Interface
            "help_title": "도움말",
            "help_guide_title": "사용 가이드",
            "help_core_features": "핵심 기능",
            "help_operation_guide": "조작 가이드",
            "help_preset_management": "프리셋 관리",
            
            // Core Features
            "help_timeline_view": "타임라인 뷰",
            "help_timeline_view_desc": "앱은 퇴근 후 시간 계획(16:30-24:00)에 초점을 맞춰 직관적인 타임라인 뷰를 제공합니다.",
            "help_activity_cards": "활동 카드",
            "help_activity_cards_desc": "프리셋 템플릿을 타임라인으로 드래그하여 활동 카드를 생성하고 다양한 부모-자녀 활동을 쉽게 관리할 수 있습니다.",
            "help_preset_templates": "프리셋 템플릿",
            "help_preset_templates_desc": "일반적인 부모-자녀 활동 템플릿이 내장되어 있으며 사용자 정의 템플릿을 만들어 계획 효율성을 높일 수 있습니다.",
            "help_smart_conflict": "스마트 충돌 감지",
            "help_smart_conflict_desc": "시스템이 시간 충돌을 자동으로 감지하여 합리적인 부모-자녀 활동 일정을 보장합니다.",
            
            // Operation Steps
            "help_step_create": "활동 생성",
            "help_step_create_desc": "왼쪽 프리셋 카드 영역에서 템플릿을 타임라인으로 드래그하여 활동을 생성합니다.",
            "help_step_edit": "활동 편집",
            "help_step_edit_desc": "타임라인의 활동 카드를 탭하여 이름, 시간, 색상 등 세부사항을 편집합니다.",
            "help_step_move": "활동 이동",
            "help_step_move_desc": "활동 카드를 길게 눌러 드래그하여 다른 시간대로 이동합니다.",
            "help_step_complete": "활동 완료",
            "help_step_complete_desc": "활동 카드 우측 상단의 원형 아이콘을 탭하여 완료로 표시합니다.",
            "help_step_delete": "활동 삭제",
            "help_step_delete_desc": "편집 모드에서 활동 카드 왼쪽 상단의 삭제 버튼을 탭하여 삭제합니다.",
            
            // Preset Management Steps
            "help_step_add_preset": "프리셋 추가",
            "help_step_add_preset_desc": "프리셋 카드 영역 우측 상단의 플러스 버튼을 탭하여 새 프리셋 템플릿을 추가합니다.",
            "help_step_edit_preset": "프리셋 편집",
            "help_step_edit_preset_desc": "편집 모드에서 프리셋 카드 왼쪽 상단의 편집 버튼을 탭하여 수정합니다.",
            "help_step_delete_preset": "프리셋 삭제",
            "help_step_delete_preset_desc": "편집 모드에서 프리셋 카드 왼쪽 상단의 삭제 버튼을 탭하여 삭제합니다.",
            
            // Old help interface (keep for compatibility)
            "help_drag_drop": "드래그 앤 드롭",
            "help_drag_drop_desc": "사이드바의 프리셋을 타임라인으로 드래그하여 활동 생성",
            "help_edit_activity": "활동 편집",
            "help_edit_activity_desc": "활동 카드를 탭하여 내용 편집",
            "help_conflict_rules": "충돌 규칙",
            "help_conflict_rules_desc": "최대 2개 활동이 겹칠 수 있으며, 겹침 클러스터는 하나만 허용",
            "help_time_snap": "시간 정렬",
            "help_time_snap_desc": "모든 활동은 자동으로 5분 단위로 정렬됩니다",
            
            // Default Preset Activities
            "preset_homework": "숙제 시간",
            "preset_game": "놀이 시간",
            "preset_reading": "독서 시간",
            "preset_outdoor": "야외 활동",
            "preset_bedtime_story": "잠자리 동화",
            "preset_bath_time": "목욕 시간",
            "preset_dinner": "저녁 시간",
            "preset_study": "학습 시간",
            
            // About Page
            "about_title": "가족 시간 플래너 정보",
            "about_version": "버전",
            "about_description": "가족을 위한 시간 관리 앱으로 부모가 퇴근 후 자녀와의 시간을 계획하는 데 도움",
            "about_developer": "개발자",
            "about_contact": "연락처",
            "about_privacy": "개인정보 처리방침",
            "about_eula": "사용자 약관",
            "legal_information": "법적 정보",
            "build": "빌드",
            "license_agreement": "라이센스 약관",
            "copyright": "© 2025 [광저우 유메이 테크놀로지]. 모든 권리 보유。",
            
            // EULA 콘텐츠
            "eula_title": "최종 사용자 라이센스 약관",
            "eula_authorization": "라이센스",
            "eula_authorization_content": "본 앱은 App Store를 통해 라이센스가 제공되며, 표준 App Store 약관 및 본 계약에 따랍니다.",
            "eula_restrictions": "사용 제한",
            "eula_restrictions_intro": "다음 행위는 금지됩니다:",
            "eula_restriction_1": "• 역공학, 역컴파일 또는 애플리케이션의 소스 코드를 얻으려는 시도",
            "eula_restriction_2": "• 애플리케이션의 수정, 적응 또는 파생 작품 생성",
            "eula_restriction_3": "• 애플리케이션의 판매, 임대 또는 기타 방식의 양도",
            "eula_disclaimer": "면책 조항",
            "eula_disclaimer_content": "애플리케이션은 \"현상 그대로\" 제공되며 어떠한 보증도 하지 않습니다. 애플리케이션 사용 또는 사용 불능으로 인한 손해에 대해 개발자는 책임을 지지 않습니다.",
            "eula_intellectual_property": "지적 재산권",
            "eula_intellectual_property_content": "애플리케이션에 대한 모든 권리, 소유권 및 이익은 개발자에게 귀속됩니다.",
            "eula_governing_law": "준거법",
            "eula_governing_law_content": "본 계약은 중국 법률에 따랍니다.",
            
            // 개인정보 처리방침
            "privacy_title": "개인정보 처리방침",
            "privacy_info_collection": "정보 수집",
            "privacy_info_collection_content": "가족 시간 플래너는 개인 신원 정보를 수집, 저장 또는 전송하지 않습니다. 모든 데이터는 사용자의 장치에 안전하게 저장됩니다.",
            "privacy_data_usage": "데이터 사용",
            "privacy_data_usage_content": "애플리케이션에서 사용하는 모든 데이터는 핵심 기능 제공에만 사용되며 제3자와 공유되지 않습니다.",
            "privacy_data_security": "데이터 보안",
            "privacy_data_security_content": "사용자 데이터 보호를 위해 적절한 보안 조치를 취하지만, 데이터가 로칼 장치에 저장되므로 데이터 보안은 주로 장치의 보안성에 의존합니다.",
            "privacy_permissions": "권한",
            "privacy_permissions_content": "본 애플리케이션은 특별한 권한을 요청하지 않습니다.",
            "privacy_contact": "문의하기",
            "privacy_contact_content": "본 개인정보 처리방침에 대한 질문이 있으시면 support@dailyplanner.com으로 연락해 주세요.",
        ]
    ]
    
    /// 设置语言
    func setLanguage(_ language: LocalizationService.SupportedLanguage) {
        currentLanguage = language
        
        // 保存到 UserDefaults
        UserDefaults.standard.set(language.rawValue, forKey: "selectedLanguage")
        UserDefaults.standard.set([language.rawValue], forKey: "AppleLanguages")
        UserDefaults.standard.synchronize()
        
        print("🌐 语言切换成功: \(language.displayName)")
    }
    
    /// 获取本地化字符串
    func localized(_ key: String) -> String {
        return localizations[currentLanguage]?[key] ?? key
    }
}

/// 扩展 String 以支持内嵌本地化
extension String {
    var embeddedLocalized: String {
        return EmbeddedLocalizationService.shared.localized(self)
    }
}