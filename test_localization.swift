#!/usr/bin/env swift

import Foundation

/// 本地化测试脚本
/// 检验所有本地化文件的完整性和一致性

struct LocalizationTester {
    let baseLanguage = "zh-Hans"
    let supportedLanguages = ["zh-Hans", "en", "ja", "ko"]
    
    func run() {
        print("🚀 开始本地化测试...")
        print("📍 当前目录: \(FileManager.default.currentDirectoryPath)")
        
        // 1. 检查本地化文件是否存在
        checkLocalizationFilesExist()
        
        // 2. 检查本地化键的完整性
        checkLocalizationKeysCompleteness()
        
        // 3. 检查应用标题翻译
        testAppTitleTranslations()
        
        print("✅ 本地化测试完成")
    }
    
    func checkLocalizationFilesExist() {
        print("\n📁 检查本地化文件存在性...")
        
        for language in supportedLanguages {
            let filePath = "DailyPlanner/Resources/\(language).lproj/Localizable.strings"
            let fileExists = FileManager.default.fileExists(atPath: filePath)
            let status = fileExists ? "✅" : "❌"
            print("  \(status) \(language): \(filePath)")
        }
    }
    
    func checkLocalizationKeysCompleteness() {
        print("\n🔑 检查本地化键完整性...")
        
        guard let baseKeys = getKeysFromFile(language: baseLanguage) else {
            print("❌ 无法读取基础语言文件: \(baseLanguage)")
            return
        }
        
        print("  基础语言 (\(baseLanguage)) 包含 \(baseKeys.count) 个键")
        
        for language in supportedLanguages where language != baseLanguage {
            guard let keys = getKeysFromFile(language: language) else {
                print("  ❌ \(language): 无法读取文件")
                continue
            }
            
            let missingKeys = baseKeys.subtracting(keys)
            let extraKeys = keys.subtracting(baseKeys)
            
            if missingKeys.isEmpty && extraKeys.isEmpty {
                print("  ✅ \(language): 完整 (\(keys.count) 个键)")
            } else {
                print("  ⚠️  \(language): \(keys.count) 个键")
                if !missingKeys.isEmpty {
                    print("    缺失: \(missingKeys.sorted())")
                }
                if !extraKeys.isEmpty {
                    print("    多余: \(extraKeys.sorted())")
                }
            }
        }
    }
    
    func testAppTitleTranslations() {
        print("\n🌐 测试应用标题翻译...")
        
        let expectedTitles = [
            "zh-Hans": "亲子时间规划师",
            "en": "Daily Planner",
            "ja": "ファミリー時間プランナー",
            "ko": "가족 시간 플래너"
        ]
        
        for (language, expectedTitle) in expectedTitles {
            if let translation = getTranslation(key: "app_title", language: language) {
                let status = translation == expectedTitle ? "✅" : "⚠️"
                print("  \(status) \(language): \(translation)")
                if translation != expectedTitle {
                    print("    期望: \(expectedTitle)")
                }
            } else {
                print("  ❌ \(language): app_title 键不存在")
            }
        }
    }
    
    func getKeysFromFile(language: String) -> Set<String>? {
        let filePath = "DailyPlanner/Resources/\(language).lproj/Localizable.strings"
        
        guard let content = try? String(contentsOfFile: filePath, encoding: .utf8) else {
            return nil
        }
        
        let lines = content.components(separatedBy: .newlines)
        var keys = Set<String>()
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
            if trimmed.hasPrefix("\"") && trimmed.contains("\" = \"") {
                if let endIndex = trimmed.firstIndex(of: "\"", offsetBy: 1) {
                    let key = String(trimmed[trimmed.index(after: trimmed.startIndex)..<endIndex])
                    keys.insert(key)
                }
            }
        }
        
        return keys
    }
    
    func getTranslation(key: String, language: String) -> String? {
        let filePath = "DailyPlanner/Resources/\(language).lproj/Localizable.strings"
        
        guard let content = try? String(contentsOfFile: filePath, encoding: .utf8) else {
            return nil
        }
        
        let lines = content.components(separatedBy: .newlines)
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
            if trimmed.hasPrefix("\"\(key)\" = \"") {
                let startIndex = trimmed.index(trimmed.startIndex, offsetBy: key.count + 5) // "key" = "
                if let endIndex = trimmed.lastIndex(of: "\"") {
                    return String(trimmed[startIndex..<endIndex])
                }
            }
        }
        
        return nil
    }
}

extension String {
    func firstIndex(of character: Character, offsetBy offset: Int) -> String.Index? {
        var currentIndex = startIndex
        var count = 0
        
        while currentIndex < endIndex {
            if self[currentIndex] == character {
                if count == offset {
                    return currentIndex
                }
                count += 1
            }
            currentIndex = index(after: currentIndex)
        }
        
        return nil
    }
}

// 运行测试
LocalizationTester().run()