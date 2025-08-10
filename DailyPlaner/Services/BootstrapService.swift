import Foundation
import SwiftData

enum BootstrapService {
    // 首启注入（仅当表为空）
    static func bootstrapIfNeeded(context: ModelContext) {
        do {
            let desc = FetchDescriptor<ActivityPreset>()
            let isEmpty = try context.fetch(desc).isEmpty
            guard isEmpty else { return }
            try seedPresets(context: context)
        } catch {
            #if DEBUG
            print("BootstrapService error: \(error)")
            #endif
        }
    }

    // 无条件注入内置预设（按名称去重），按钮可直接调用
    static func seedPresets(context: ModelContext) throws {
        let now = Date()
        let builtins: [(String, Int, String)] = [
            ("作业时间", 30, "#FFB6C1"),
            ("晚餐时间", 45, "#FFDAB9"),
            ("阅读时间", 20, "#FFF68F"),
            ("游戏时间", 30, "#98FB98"),
            ("洗漱时间", 15, "#87CEEB"),
            ("睡前故事", 15, "#E6E6FA")
        ]

        let existing = try context.fetch(FetchDescriptor<ActivityPreset>())
        let names = Set(existing.map { $0.name })
        var nextIndex = (existing.map { $0.sortIndex }.max() ?? -1) + 1

        for (name, dur, color) in builtins where !names.contains(name) {
            let preset = ActivityPreset(
                name: name,
                defaultDurationMin: dur,
                colorHex: color,
                sortIndex: nextIndex,
                createdAt: now,
                updatedAt: now
            )
            nextIndex += 1
            context.insert(preset)
        }
        try context.save()
    }
}
