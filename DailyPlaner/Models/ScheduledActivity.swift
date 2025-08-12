import Foundation
import SwiftData

@Model
final class ScheduledActivity {
    // 唯一标识（业务侧）
    @Attribute(.unique) var id: UUID
    // 存储“纯日期”（本地时区，去时分秒）
    var day: Date
    var name: String                  // 1..10
    var startMinFrom1700: Int         // 0..420
    var durationMin: Int              // 5..270, step 5
    var colorHex: String              // 白名单
    var completed: Bool               // 默认 false
    var sourcePresetId: UUID?
    var createdAt: Date?
    var updatedAt: Date?

    init(
        id: UUID = UUID(),
        day: Date,
        name: String,
        startMinFrom1700: Int,
        durationMin: Int,
        colorHex: String,
        completed: Bool = false,
        sourcePresetId: UUID? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.day = DateHelper.startOfLocalDay(day)
        self.name = name
        self.startMinFrom1700 = startMinFrom1700
        self.durationMin = durationMin
        self.colorHex = ColorPalette.normalizedHex(colorHex)
        self.completed = completed
        self.sourcePresetId = sourcePresetId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var endMinFrom1700: Int { startMinFrom1700 + durationMin }

    var eventSeg: EventSeg {
        EventSeg(id: id, start: startMinFrom1700, end: endMinFrom1700)
    }

    // 基础校验（不含冲突策略）
    static func validateFields(name: String, start: Int, duration: Int, colorHex: String) -> Bool {
        let nameOK = (1...10).contains(name.count)
        let startOK = start >= 0 && start < AppConfig.totalMinutes
        let durOK = duration % AppConfig.durationStep == 0 &&
                    duration >= AppConfig.minDuration &&
                    duration <= AppConfig.maxDuration
        let within = (start + duration) <= AppConfig.totalMinutes
        let colorOK = ColorPalette.isValid(hex: ColorPalette.normalizedHex(colorHex))
        return nameOK && startOK && durOK && within && colorOK
    }

    func touchUpdatedAt() {
        updatedAt = Date()
    }

    // 便捷修改，保证吸附与边界
    func setStartSnapped(_ minutes: Int) {
        let snapped = AppConfig.snap(minutes)
        if snapped >= 0 && snapped + durationMin <= AppConfig.totalMinutes {
            startMinFrom1700 = snapped
            touchUpdatedAt()
        }
    }

    func setDurationSnapped(_ minutes: Int) {
        let snapped = max(AppConfig.minDuration,
                          min(AppConfig.maxDuration,
                              (minutes / AppConfig.durationStep) * AppConfig.durationStep))
        if startMinFrom1700 + snapped <= AppConfig.totalMinutes {
            durationMin = snapped
            touchUpdatedAt()
        }
    }
}
