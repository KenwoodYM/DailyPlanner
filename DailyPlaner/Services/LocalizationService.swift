import Foundation
import SwiftUI

/// 本地化服务，提供统一的字符串本地化方法
enum LocalizationService {
    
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
    
    /// 获取本地化字符串
    static func localized(_ key: String, comment: String = "") -> String {
        return NSLocalizedString(key, comment: comment)
    }
    
    /// 获取本地化字符串（带参数）
    static func localized(_ key: String, _ args: CVarArg..., comment: String = "") -> String {
        let format = NSLocalizedString(key, comment: comment)
        return String(format: format, arguments: args)
    }
    
    /// 获取当前语言
    static var currentLanguage: SupportedLanguage {
        // iOS 15 兼容的语言检测方式
        let currentLanguageCode = Locale.current.languageCode ?? "en"
        return SupportedLanguage(rawValue: currentLanguageCode) ?? .english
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