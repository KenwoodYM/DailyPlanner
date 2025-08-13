import Foundation
import CoreData

enum BootstrapService {
    // 首启注入（仅当表为空）
    static func bootstrapIfNeeded(context: NSManagedObjectContext) {
        let request: NSFetchRequest<ActivityPreset> = ActivityPreset.fetchRequest()
        do {
            let count = try context.count(for: request)
            guard count == 0 else { return }
            try seedPresets(context: context)
        } catch {
            #if DEBUG
            print("BootstrapService error: \(error)")
            #endif
        }
    }

    // 无条件注入内置预设（按名称去重），按钮可直接调用
    static func seedPresets(context: NSManagedObjectContext) throws {
        let now = Date()
        let builtins: [(String, Int, String)] = [
            ("作业", 30, "#FFD1DC"),  // 樱花粉（浅粉）
            ("晚餐", 45, "#FFC3A0"),  // 蜜桃橙
            ("阅读", 20, "#FFFACD"),  // 香草黄
            ("游戏", 30, "#B5EAD7"),  // 薄荷绿
            ("洗漱", 15, "#A2D2FF"),  // 天空蓝
            ("故事", 15, "#E6E6FA"),  // 薰衣草紫
            ("洗澡", 15, "#B0E0E6"),  // 粉蓝
            ("运动", 15, "#ACE1AF"),  // 嫩草绿
        ]

        let request: NSFetchRequest<ActivityPreset> = ActivityPreset.fetchRequest()
        let existing: [ActivityPreset]
        do {
            existing = try context.fetch(request)
        } catch {
            existing = []
        }
        
        let names = Set(existing.map { $0.name })
        var nextIndex = Int16((existing.map { Int($0.sortIndex) }.max() ?? -1) + 1)

        for (name, dur, color) in builtins where !names.contains(name) {
            let preset = ActivityPreset(context: context)
            preset.id = UUID()
            preset.name = name
            preset.defaultDurationMin = Int16(dur)
            preset.colorHex = color
            preset.sortIndex = nextIndex
            preset.createdAt = now
            preset.updatedAt = now
            nextIndex += 1
        }
        try context.save()
    }
}
