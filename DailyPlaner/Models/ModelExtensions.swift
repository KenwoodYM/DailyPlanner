import Foundation

// 让 SwiftUI 的 sheet(item:), ForEach 等可直接使用模型实例作为 Identifiable
extension ScheduledActivity: Identifiable {}
extension ActivityPreset: Identifiable {}