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
        self.id = preset.id ?? UUID()
        self.name = preset.name ?? ""
        self.durationMin = Int(preset.defaultDurationMin)
        self.colorHex = preset.colorHex ?? "#FFB6C1"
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
        self.id = activity.id ?? UUID()
        self.name = activity.name ?? ""
        self.durationMin = Int(activity.durationMin)
        self.colorHex = activity.colorHex ?? "#FFB6C1"
        self.startMinFrom1700 = Int(activity.startMinFrom1700)
    }
}
