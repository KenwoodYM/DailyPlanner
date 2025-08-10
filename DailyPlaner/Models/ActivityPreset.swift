import Foundation
import SwiftData

@Model
final class ActivityPreset {
    // 唯一标识（业务侧）
    @Attribute(.unique) var id: UUID
    var name: String           // 1..10
    var defaultDurationMin: Int? // 5..270, step 5；为兼容旧库迁移改为可选
    var colorHex: String       // 白名单
    var sortIndex: Int
    var createdAt: Date?
    var updatedAt: Date?

    init(
        id: UUID = UUID(),
        name: String,
        defaultDurationMin: Int,
        colorHex: String,
        sortIndex: Int,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.defaultDurationMin = defaultDurationMin
        self.colorHex = ColorPalette.normalizedHex(colorHex)
        self.sortIndex = sortIndex
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    // 校验
    static func validate(name: String, duration: Int, colorHex: String) -> Bool {
        let lenOK = (1...10).contains(name.count)
        let durOK = duration % AppConfig.durationStep == 0 &&
                    duration >= AppConfig.minDuration &&
                    duration <= AppConfig.maxDuration
        let colorOK = ColorPalette.isValid(hex: ColorPalette.normalizedHex(colorHex))
        return lenOK && durOK && colorOK
    }

    func touchUpdatedAt() {
        updatedAt = Date()
    }
}