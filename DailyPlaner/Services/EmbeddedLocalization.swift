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