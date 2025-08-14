import Foundation

// 让 SwiftUI 的 sheet(item:), ForEach 等可直接使用模型实例作为 Identifiable
// 注意：Core Data 已自动为有 id 属性的实体实现了 Identifiable，无需重复扩展

// 为 ScheduledActivity 添加 eventSeg 计算属性
// startMinFrom1700 现在表示从 16:30 开始的分钟数
extension ScheduledActivity {
    var eventSeg: EventSeg {
        let start = Int(startMinFrom1700)
        let duration = Int(durationMin)
        return EventSeg(id: id ?? UUID(), start: start, end: start + duration)
    }
    
    // 触摸更新时间
    func touchUpdatedAt() {
        updatedAt = Date()
    }
}

// 为 ActivityPreset 添加验证方法
extension ActivityPreset {
    static func validate(name: String, duration: Int, colorHex: String) -> Bool {
        return !name.isEmpty && 
               name.count <= 10 && 
               duration >= 15 && 
               duration <= 120 && 
               !colorHex.isEmpty
    }
}

// 为 ScheduledActivity 添加验证方法
extension ScheduledActivity {
    static func validateFields(name: String, start: Int, duration: Int, colorHex: String) -> Bool {
        return !name.isEmpty && 
               name.count <= 10 && 
               start >= 0 && 
               start <= 450 && // 16:30-24:00 = 7.5小时 = 450分钟
               duration >= 15 && 
               duration <= 120 && 
               !colorHex.isEmpty
    }
}