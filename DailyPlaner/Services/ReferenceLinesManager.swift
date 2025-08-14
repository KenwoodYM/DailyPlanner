import Foundation

// 全局参照线设置
struct GlobalReferenceLines: Codable {
    var activityStartTime: Int  // 活动开始时间（相对16:30的分钟数）
    var bedtimeTime: Int        // 睡觉时间（相对16:30的分钟数）
    
    init(activityStartTime: Int = 60, bedtimeTime: Int = 330) {
        self.activityStartTime = activityStartTime
        self.bedtimeTime = bedtimeTime
    }
}

class ReferenceLinesManager: ObservableObject {
    static let shared = ReferenceLinesManager()
    
    @Published var referenceLines: GlobalReferenceLines
    
    private init() {
        referenceLines = ReferenceLinesManager.loadFromUserDefaults()
    }
    
    private static func loadFromUserDefaults() -> GlobalReferenceLines {
        guard let data = UserDefaults.standard.data(forKey: "GlobalReferenceLines"),
              let lines = try? JSONDecoder().decode(GlobalReferenceLines.self, from: data) else {
            // 默认值：活动开始时间 17:30 (60分钟)，睡觉时间 22:00 (330分钟)
            return GlobalReferenceLines(activityStartTime: 60, bedtimeTime: 330)
        }
        return lines
    }
    
    private func saveToUserDefaults() {
        guard let data = try? JSONEncoder().encode(referenceLines) else { return }
        UserDefaults.standard.set(data, forKey: "GlobalReferenceLines")
    }
    
    func updateActivityStartTime(_ minutes: Int) {
        referenceLines.activityStartTime = minutes
        saveToUserDefaults()
    }
    
    func updateBedtimeTime(_ minutes: Int) {
        referenceLines.bedtimeTime = minutes
        saveToUserDefaults()
    }
}