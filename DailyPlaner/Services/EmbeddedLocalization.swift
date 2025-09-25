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