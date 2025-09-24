#!/usr/bin/env swift

import Foundation

/// iOS 15 兼容性检查脚本
/// 扫描代码中可能不兼容 iOS 15 的 API 使用

struct iOS15CompatibilityChecker {
    
    // iOS 16+ 的 API 特性
    let ios16PlusAPIs = [
        "Locale.current.language.languageCode": "iOS 16+, 应使用 Locale.current.languageCode",
        "\\.dismiss": "Environment(\\.dismiss) 在某些用法下需要注意 iOS 15 兼容性",
        ".toolbar": "在某些复杂用法下可能需要 iOS 15 兼容性检查",
        "@available(iOS 17": "显式要求 iOS 17+",
        "@available(iOS 16": "显式要求 iOS 16+",
        ".navigationBarItems": "已弃用但 iOS 15 兼容",
    ]
    
    // iOS 15 不支持的 SwiftUI 特性
    let unsupportedInIOS15 = [
        ".refreshable": "iOS 15+ 支持",
        ".searchable": "iOS 15+ 支持", 
        ".badge": "iOS 15+ 支持",
        "AsyncImage": "iOS 15+ 支持",
        ".task": "iOS 15+ 支持",
        ".confirmationDialog": "iOS 15+ 支持，但应检查具体用法",
    ]
    
    func run() {
        print("🔍 开始 iOS 15 兼容性检查...")
        print("📍 当前目录: \(FileManager.default.currentDirectoryPath)")
        
        let swiftFiles = findSwiftFiles()
        print("📄 找到 \(swiftFiles.count) 个 Swift 文件")
        
        var issuesFound = 0
        
        for filePath in swiftFiles {
            let issues = checkFile(filePath)
            if !issues.isEmpty {
                print("\n⚠️  \(filePath):")
                for issue in issues {
                    print("  - \(issue)")
                    issuesFound += 1
                }
            }
        }
        
        if issuesFound == 0 {
            print("\n✅ 未发现 iOS 15 兼容性问题")
        } else {
            print("\n❌ 发现 \(issuesFound) 个潜在的兼容性问题")
        }
        
        print("\n📋 iOS 15 兼容性建议:")
        print("  • 最低部署目标应设置为 iOS 15.0")
        print("  • 避免使用 iOS 16+ 专有的 API")
        print("  • 使用 @available 检查进行条件编译")
        print("  • 在 iOS 15 设备或模拟器上进行实际测试")
    }
    
    func findSwiftFiles() -> [String] {
        var swiftFiles: [String] = []
        
        let fileManager = FileManager.default
        let enumerator = fileManager.enumerator(atPath: ".")
        
        while let element = enumerator?.nextObject() as? String {
            if element.hasSuffix(".swift") && !element.contains("/.build/") {
                swiftFiles.append(element)
            }
        }
        
        return swiftFiles.sorted()
    }
    
    func checkFile(_ filePath: String) -> [String] {
        var issues: [String] = []
        
        guard let content = try? String(contentsOfFile: filePath, encoding: .utf8) else {
            return ["无法读取文件"]
        }
        
        let lines = content.components(separatedBy: .newlines)
        
        for (lineNumber, line) in lines.enumerated() {
            // 检查 iOS 16+ API
            for (api, description) in ios16PlusAPIs {
                if line.contains(api) {
                    issues.append("第 \(lineNumber + 1) 行: \(api) - \(description)")
                }
            }
            
            // 检查 iOS 15 不支持的特性
            for (feature, description) in unsupportedInIOS15 {
                if line.contains(feature) {
                    issues.append("第 \(lineNumber + 1) 行: \(feature) - \(description)")
                }
            }
            
            // 检查其他潜在问题
            if line.contains("@available") && (line.contains("iOS 16") || line.contains("iOS 17")) {
                issues.append("第 \(lineNumber + 1) 行: 显式要求更高版本的 iOS")
            }
        }
        
        return issues
    }
}

// 运行检查
iOS15CompatibilityChecker().run()