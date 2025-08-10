import SwiftUI
import UniformTypeIdentifiers

struct PresetTransfer: Codable, Transferable, Identifiable {
    let id: UUID
    let name: String
    let durationMin: Int
    let colorHex: String

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .data)
    }

    init(preset: ActivityPreset) {
        self.id = preset.id
        self.name = preset.name
        self.durationMin = preset.defaultDurationMin ?? 30
        self.colorHex = preset.colorHex
    }
}

struct ActivityTransfer: Codable, Transferable, Identifiable {
    let id: UUID
    let name: String
    let durationMin: Int
    let colorHex: String
    let startMinFrom1700: Int

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .data)
    }

    init(activity: ScheduledActivity) {
        self.id = activity.id
        self.name = activity.name
        self.durationMin = activity.durationMin
        self.colorHex = activity.colorHex
        self.startMinFrom1700 = activity.startMinFrom1700
    }
}
