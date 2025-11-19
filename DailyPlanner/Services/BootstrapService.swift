import Foundation
import CoreData

enum BootstrapService {
    // Bootstrap injection on first launch (only when table is empty)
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

    // Unconditional injection of built-in presets (deduplicated by name)
    static func seedPresets(context: NSManagedObjectContext) throws {
        let now = Date()
        let builtins: [(String, Int, String)] = [
            ("preset_homework".localized, 30, "#FFD1DC"),  // Cherry blossom pink
            ("preset_dinner".localized, 30, "#FFC3A0"),    // Peach orange
            ("preset_reading".localized, 15, "#FFFACD"),   // Vanilla yellow
            ("preset_game".localized, 15, "#B5EAD7"),      // Mint green
            ("preset_bath_time".localized, 10, "#B0E0E6"), // Powder blue
            ("preset_bedtime_story".localized, 15, "#E6E6FA"), // Lavender
            ("preset_outdoor".localized, 15, "#ACE1AF"),   // Tender grass green
            ("preset_study".localized, 20, "#A2D2FF"),     // Sky blue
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
