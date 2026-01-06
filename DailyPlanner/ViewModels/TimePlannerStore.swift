import Foundation
import SwiftUI
import CoreData

@MainActor
final class TimePlannerStore: ObservableObject {
    private var context: NSManagedObjectContext?

    @Published var day: Date = DateHelper.todayLocal() {
        didSet {
            loadActivities(for: day)
        }
    }
    @Published private(set) var presets: [ActivityPreset] = []
    @Published private(set) var activities: [ScheduledActivity] = []
    @Published var deleteMode: Bool = false
    
    // 庆祝动画触发状态
    @Published var showCelebration: Bool = false
    @Published var celebrationMessage: String = "太棒了！"

    // 计算属性：当日是否已有冲突
    var hadConflictBefore: Bool {
        let segs = activities.map { $0.eventSeg }
        return OverlapPolicy.hadConflict(segs)
    }
    
    // 计算属性：当日是否全部完成
    var allCompleted: Bool {
        !activities.isEmpty && activities.allSatisfy { $0.completed }
    }

    init(context: NSManagedObjectContext? = nil) {
        self.context = context
        if context != nil {
            reloadAll()
        }
    }

    func attach(context: NSManagedObjectContext) {
        self.context = context
    }

    func reloadAll() {
        loadPresets()
        loadActivities(for: day)
    }

    func loadPresets() {
        guard let context else { 
            #if DEBUG
            print("loadPresets failed: no context")
            #endif
            return 
        }
        
        #if DEBUG
        print("Loading presets")
        #endif
        
        let request: NSFetchRequest<ActivityPreset> = ActivityPreset.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "sortIndex", ascending: true)]
        
        do {
            presets = try context.fetch(request)
            #if DEBUG
            print("Loaded \(presets.count) presets")
            #endif
        } catch {
            #if DEBUG
            print("loadPresets error: \(error)")
            #endif
            presets = []
        }
    }

    // 删除预设（不影响既有活动）
    func deletePreset(_ preset: ActivityPreset) {
        guard let context else { 
            #if DEBUG
            print("deletePreset failed: no context")
            #endif
            return 
        }
        
        #if DEBUG
        print("Deleting preset: \(preset.name ?? "Unknown")")
        #endif
        
        context.delete(preset)
        do {
            try context.save()
            #if DEBUG
            print("Preset deleted successfully, reloading presets")
            #endif
            loadPresets()
        } catch {
            #if DEBUG
            print("deletePreset error: \(error)")
            #endif
        }
    }
    
    // 更新预设
    func updatePreset(_ preset: ActivityPreset, newName: String, newDuration: Int, newColorHex: String) -> Result<Void, Error> {
        guard let context else { return .failure(NSError(domain: "NoContext", code: -1)) }
        
        // 校验参数
        let trimmedName = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty && trimmedName.count <= 10 else {
            return .failure(NSError(domain: "TimePlannerStore", code: 1, userInfo: [NSLocalizedDescriptionKey: "预设名称必须在1-10个字符之间"]))
        }
        
        guard ColorPalette.allowedColors.contains(newColorHex) else {
            return .failure(NSError(domain: "TimePlannerStore", code: 2, userInfo: [NSLocalizedDescriptionKey: "颜色不在允许范围内"]))
        }
        
        guard newDuration >= AppConfig.minDuration && newDuration <= AppConfig.maxDuration else {
            return .failure(NSError(domain: "TimePlannerStore", code: 3, userInfo: [NSLocalizedDescriptionKey: "时长必须在 \(AppConfig.minDuration) 到 \(AppConfig.maxDuration) 分钟之间"]))
        }
        
        // 更新预设
        preset.name = trimmedName
        preset.defaultDurationMin = Int16(newDuration)
        preset.colorHex = newColorHex
        preset.updatedAt = Date()
        
        do {
            try context.save()
            loadPresets()
            return .success(())
        } catch {
            return .failure(error)
        }
    }

    func loadActivities(for day: Date) {
        guard let context else { 
            #if DEBUG
            print("loadActivities failed: no context")
            #endif
            return 
        }
        let d = DateHelper.startOfLocalDay(day)
        
        #if DEBUG
        print("Loading activities for day: \(d)")
        #endif
        
        let request: NSFetchRequest<ScheduledActivity> = ScheduledActivity.fetchRequest()
        request.predicate = NSPredicate(format: "day == %@", d as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(key: "startMinFrom1700", ascending: true)]
        
        do {
            activities = try context.fetch(request)
            #if DEBUG
            print("Loaded \(activities.count) activities")
            #endif
        } catch {
            #if DEBUG
            print("loadActivities error: \(error)")
            #endif
            activities = []
        }
    }

    func prevDay() {
        day = DateHelper.addDays(day, days: -1)
    }

    func nextDay() {
        day = DateHelper.addDays(day, days: 1)
    }

    // 从预设创建活动副本（唯一创建方式）
    @discardableResult
    func createFromPreset(_ preset: ActivityPreset, atStart startMin: Int) -> Result<Void, Error> {
        guard let context else { return .failure(NSError(domain: "NoContext", code: -1)) }
        let snapped = AppConfig.snap(startMin)
        let duration = Int(preset.defaultDurationMin)
        let color = ColorPalette.normalizedHex(preset.colorHex ?? "#FFB6C1")
        guard ScheduledActivity.validateFields(name: preset.name ?? "", start: snapped, duration: duration, colorHex: color) else {
            return .failure(NSError(domain: "FieldInvalid", code: -2))
        }
        guard AppConfig.isWithinBounds(start: snapped, duration: duration) else {
            return .failure(NSError(domain: "OutOfBounds", code: -3, userInfo: [NSLocalizedDescriptionKey: "超出 16:30-24:00 范围，无法放置"]))
        }

        let beforeSegs = activities.map { $0.eventSeg }
        let hadBefore = OverlapPolicy.hadConflict(beforeSegs)
        let candidate = EventSeg(id: UUID(), start: snapped, end: snapped + duration)
        switch OverlapPolicy.validate(before: beforeSegs, candidate: candidate, hadConflictBefore: hadBefore) {
        case .failure(let reason):
            return .failure(NSError(domain: "OverlapDenied", code: -4, userInfo: [NSLocalizedDescriptionKey: reason.message]))
        case .success:
            break
        }

        let act = ScheduledActivity(context: context)
        act.id = candidate.id
        act.day = day
        act.name = preset.name ?? ""
        act.startMinFrom1700 = Int16(snapped)
        act.durationMin = Int16(duration)
        act.colorHex = color
        act.completed = false
        act.sourcePresetId = preset.id
        act.createdAt = Date()
        act.updatedAt = Date()

        do {
            try context.save()
            loadActivities(for: day)
            return .success(())
        } catch {
            return .failure(error)
        }
    }

    func toggleCompleted(_ act: ScheduledActivity) {
        guard let context else { return }
        act.completed.toggle()
        act.touchUpdatedAt()
        do {
            try context.save()
            // 即时刷新以保持排序或样式
            objectWillChange.send()
            
            // 检测是否全部完成，触发庆祝动画
            if allCompleted {
                celebrationMessage = generateCelebrationMessage()
                showCelebration = true
            }
        } catch {
            #if DEBUG
            print("toggleCompleted error: \(error)")
            #endif
        }
    }
    
    // 根据完成情况生成鼓励语
    private func generateCelebrationMessage() -> String {
        let count = activities.count
        let messages = [
            "太棒了！今天的 \(count) 个活动全部完成啦！🌟",
            "哇！你真厉害！所有任务都做完了！🎉",
            "超级棒！给自己一个大大的拥抱吧！🤗",
            "任务完成！你是今天的小冠军！🏆"
        ]
        return messages.randomElement() ?? "太棒了！"
    }

    func deleteActivity(_ act: ScheduledActivity) {
        guard let context else { 
            #if DEBUG
            print("deleteActivity failed: no context")
            #endif
            return 
        }
        
        #if DEBUG
        print("Deleting activity: \(act.name ?? "Unknown")")
        #endif
        
        context.delete(act)
        do {
            try context.save()
            #if DEBUG
            print("Activity deleted successfully, reloading activities")
            #endif
            loadActivities(for: day)
        } catch {
            #if DEBUG
            print("deleteActivity error: \(error)")
            #endif
        }
    }

    // 更新（在编辑面板保存时调用）
    func updateActivity(_ act: ScheduledActivity, newName: String, newStart: Int, newDuration: Int, newColorHex: String) -> Result<Void, Error> {
        guard let context else { return .failure(NSError(domain: "NoContext", code: -1)) }
        // 字段校验
        guard ScheduledActivity.validateFields(name: newName, start: newStart, duration: newDuration, colorHex: newColorHex) else {
            return .failure(NSError(domain: "FieldInvalid", code: -2))
        }
        // 构造 before/candidate 进行冲突策略校验
        let others = activities.filter { $0 != act }
        let beforeSegs = others.map { $0.eventSeg }
        let hadBefore = OverlapPolicy.hadConflict(beforeSegs)
        let candidate = EventSeg(id: act.id ?? UUID(), start: newStart, end: newStart + newDuration)
        switch OverlapPolicy.validate(before: beforeSegs, candidate: candidate, hadConflictBefore: hadBefore) {
        case .failure(let reason):
            return .failure(NSError(domain: "OverlapDenied", code: -4, userInfo: [NSLocalizedDescriptionKey: reason.message]))
        case .success:
            break
        }

        act.name = newName
        act.startMinFrom1700 = Int16(newStart)
        act.durationMin = Int16(newDuration)
        act.colorHex = ColorPalette.normalizedHex(newColorHex)
        act.touchUpdatedAt()

        do {
            try context.save()
            loadActivities(for: day)
            return .success(())
        } catch {
            return .failure(error)
        }
    }
}