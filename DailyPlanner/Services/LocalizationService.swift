import Foundation
import SwiftUI

/// 本地化服务，提供统一的字符串本地化方法
class LocalizationService: ObservableObject {
    static let shared = LocalizationService()
    
    @Published var currentLanguage: SupportedLanguage = .simplifiedChinese
    private var currentBundle: Bundle = Bundle.main
    
    private init() {
        // 初始化时加载保存的语言
        if let saved = UserDefaults.standard.string(forKey: "selectedLanguage"),
           let language = SupportedLanguage(rawValue: saved) {
            setLanguage(language)
        }
    }
    
    /// 支持的语言列表
    enum SupportedLanguage: String, CaseIterable {
        case simplifiedChinese = "zh-Hans"
        case english = "en"
        case japanese = "ja"
        case korean = "ko"
        
        var displayName: String {
            switch self {
            case .simplifiedChinese:
                return "简体中文"
            case .english:
                return "English"
            case .japanese:
                return "日本語"
            case .korean:
                return "한국어"
            }
        }
        
        var nativeDisplayName: String {
            switch self {
            case .simplifiedChinese:
                return "简体中文"
            case .english:
                return "English"
            case .japanese:
                return "日本語"
            case .korean:
                return "한국어"
            }
        }
    }
    
    /// 设置语言并更新本地化 Bundle
    func setLanguage(_ language: SupportedLanguage) {
        currentLanguage = language
        
        // 保存语言设置
        UserDefaults.standard.set(language.rawValue, forKey: "selectedLanguage")
        UserDefaults.standard.set([language.rawValue], forKey: "AppleLanguages")
        UserDefaults.standard.synchronize()
        
        // 更新本地化 Bundle
        updateBundle(for: language)
    }
    
    /// 更新本地化 Bundle
    private func updateBundle(for language: SupportedLanguage) {
        guard let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            print("无法找到语言包: \(language.rawValue)")
            currentBundle = Bundle.main
            return
        }
        currentBundle = bundle
        print("语言切换成功: \(language.rawValue)")
    }
    
    /// 获取本地化字符串
    func localized(_ key: String, comment: String = "") -> String {
        let localizedString = currentBundle.localizedString(forKey: key, value: nil, table: nil)
        
        // 如果当前 Bundle 中没有找到，尝试使用主 Bundle
        if localizedString == key {
            return Bundle.main.localizedString(forKey: key, value: key, table: nil)
        }
        
        return localizedString
    }
    
    /// 获取本地化字符串（带参数）
    func localized(_ key: String, _ args: CVarArg..., comment: String = "") -> String {
        let format = localized(key, comment: comment)
        return String(format: format, arguments: args)
    }
    
    /// 静态方法兼容
    static func localized(_ key: String, comment: String = "") -> String {
        return shared.localized(key, comment: comment)
    }
    
    /// 静态方法兼容（带参数）
    static func localized(_ key: String, _ args: CVarArg..., comment: String = "") -> String {
        return shared.localized(key, args, comment: comment)
    }
}

/// 本地化字符串的便捷扩展
extension String {
    var localized: String {
        return LocalizationService.localized(self)
    }
    
    func localized(with args: CVarArg...) -> String {
        return LocalizationService.localized(self, args, comment: "")
    }
}