import SwiftUI
import UniformTypeIdentifiers

struct TimelineView: View {
    @ObservedObject var store: TimePlannerStore
    @StateObject private var referenceLinesManager = ReferenceLinesManager.shared
    @State private var editingAct: ScheduledActivity?
    @State private var confirmDeleteActivity: ScheduledActivity?
    @State private var showDeleteConfirmation = false
    @State private var errorMsg: String?
    @State private var dragGuideY: CGFloat? = nil // 拖拽辅助线位置
    @State private var anyDragging: Bool = false  // 新增：全局拖动态

    private let horizontalPadding: CGFloat = 12

    var body: some View {
        GeometryReader { outer in
            let fullWidth = outer.size.width
            let innerWidth = max(0, fullWidth - horizontalPadding * 2)

            ScrollView(.vertical, showsIndicators: true) {
                ZStack(alignment: .topLeading) {
                    gridLayer(width: innerWidth)
                    
                    // 拖拽辅助线
                    if let guideY = dragGuideY {
                        dragGuideLine(width: innerWidth, y: guideY)
                    }
                    
                    cardsLayer(innerWidth: innerWidth)
                }
                .frame(height: AppConfig.timelineHeight)
                .padding(.horizontal, horizontalPadding)
                .contentShape(Rectangle())
                // 统一使用 DropDelegate 处理预设拖拽（删除模式下会禁用）
                .onDrop(of: [UTType.data], delegate: PresetDropDelegate(store: store, errorMsg: $errorMsg, dragGuideY: $dragGuideY))
            }
            .background(Color(.systemBackground))
            // 用 item 绑定，避免“编辑器为空”竞态
            .sheet(item: $editingAct) { act in
                CardEditorSheet(act: act, store: store)
            }
            .alert(isPresented: Binding(get: { errorMsg != nil }, set: { if !$0 { errorMsg = nil } })) {
                Alert(title: Text(errorMsg ?? ""))
            }
            // 活动删除确认（根据iOS版本使用不同的API）
            .background {
                if #available(iOS 16.0, *) {
                    // iOS 16及以上使用confirmationDialog
                    Color.clear
                        .confirmationDialog(
                            Text("确认删除该活动？"),
                            isPresented: $showDeleteConfirmation
                        ) {
                            Button("删除", role: .destructive) {
                                if let act = confirmDeleteActivity {
                                    print("执行删除操作 - 活动: \(act.name ?? "未知")")
                                    store.deleteActivity(act)
                                    HapticsService.success()
                                }
                                // 重置状态
                                confirmDeleteActivity = nil
                                print("删除操作完成")
                            }
                            Button("取消", role: .cancel) {
                                // 重置状态
                                confirmDeleteActivity = nil
                            }
                        } message: {
                            Text(confirmDeleteActivity?.name ?? "")
                        }
                } else {
                    // iOS 15使用actionSheet
                    Color.clear
                        .actionSheet(isPresented: $showDeleteConfirmation) {
                            ActionSheet(
                                title: Text("确认删除该活动？"),
                                message: Text(confirmDeleteActivity?.name ?? ""),
                                buttons: [
                                    .destructive(Text("删除")) {
                                        if let act = confirmDeleteActivity {
                                            print("执行删除操作 - 活动: \(act.name ?? "未知")")
                                            store.deleteActivity(act)
                                            HapticsService.success()
                                        }
                                        // 重置状态
                                        confirmDeleteActivity = nil
                                        print("删除操作完成")
                                    },
                                    .cancel({
                                        // 重置状态
                                        confirmDeleteActivity = nil
                                    })
                                ]
                            )
                        }
                }
            }
        }
    }

    // 拖拽辅助线
    @ViewBuilder
    private func dragGuideLine(width: CGFloat, y: CGFloat) -> some View {
        let snappedY = AppConfig.y(fromMinutes: AppConfig.snap(AppConfig.minutes(fromY: y)))
        let minutes = AppConfig.snap(AppConfig.minutes(fromY: y))
        let timeLabel = AppConfig.hourLabel(atMinute: minutes)
        
        ZStack(alignment: .leading) {
            // 辅助线 - 使用红色
            Rectangle()
                .fill(Color.red.opacity(0.7))
                .frame(width: width, height: 2)
                .position(x: width / 2, y: snappedY)
            
            // 时间标签
            Text(timeLabel)
                .font(.caption)
                .font(.caption)
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.red)
                .clipShape(Capsule())
                .position(x: 60, y: snappedY)
        }
        .animation(.easeInOut(duration: 0.1), value: snappedY)
    }

    // 时间网格：5 分钟细线；15 分钟加深；整点标签
    @ViewBuilder
    private func gridLayer(width: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            // 5 分钟细网格
            ForEach(0...AppConfig.totalMinutes / 5, id: \.self) { idx in
                let m = idx * 5
                let y = AppConfig.y(fromMinutes: m)
                Rectangle()
                    .fill(lineColor(forMinute: m))
                    .frame(width: width, height: lineHeight(forMinute: m))
                    .position(x: width / 2, y: y)
            }

            // 整点标签 - 只在真正的整点显示（17:00, 18:00等）
            // 动态计算整点对应的分钟数（相对于起始时间16:30）
            let startTotalMinutes = AppConfig.dayStartHour * 60 + AppConfig.dayStartMinute // 16:30 = 990分钟
            let endTotalMinutes = AppConfig.dayEndHour * 60 // 24:00 = 1440分钟
            
            // 创建一个数组来存储整点时间对应的m值
            let fullHourMinutes: [Int] = (0...AppConfig.totalMinutes).filter { m in
                let totalMinutesFromMidnight = startTotalMinutes + m
                let minute = totalMinutesFromMidnight % 60
                return minute == 0 // 只保留整点时间
            }
            
            ForEach(fullHourMinutes, id: \.self) { m in
                let y = AppConfig.y(fromMinutes: m)
                HStack(spacing: 6) {
                    Text(AppConfig.hourLabel(atMinute: m))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.vertical, 2)
                        .padding(.horizontal, 6)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                    Spacer()
                }
                .frame(width: width, alignment: .leading)
                .offset(y: y - 10) // 微调到线附近
            }
            
            // 可拖放的参照线
            DraggableReferenceLine(
                referenceLinesManager: referenceLinesManager,
                lineType: .activityStart,
                width: width
            )
            
            DraggableReferenceLine(
                referenceLinesManager: referenceLinesManager,
                lineType: .bedtime,
                width: width
            )
        }
    }

    private func lineColor(forMinute m: Int) -> Color {
        if m % 60 == 0 {
            return Color.primary.opacity(0.25)
        } else if m % 15 == 0 {
            return Color.primary.opacity(0.12)
        } else {
            return Color.primary.opacity(0.06)
        }
    }

    private func lineHeight(forMinute m: Int) -> CGFloat {
        if m % 60 == 0 {
            return 1.0
        } else if m % 15 == 0 {
            return 0.6
        } else {
            return 0.35
        }
    }

    // 活动卡片层
    @ViewBuilder
    private func cardsLayer(innerWidth: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            // 空状态引导
            if store.activities.isEmpty {
                EmptyStateGuideView()
                    .frame(width: innerWidth, height: AppConfig.timelineHeight)
            }
            
            ForEach(store.activities, id: \.id) { act in
                ActivityCardView(
                    act: act,
                    all: store.activities,
                    contentWidth: innerWidth,
                    onTap: {
                        editingAct = act
                    },
                    onToggleComplete: {
                        if !store.deleteMode {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                store.toggleCompleted(act)
                            }
                            HapticsService.success()
                        }
                    },
                    onDragMove: store.deleteMode ? nil : { newStartMin in
                        switch store.updateActivity(act, newName: act.name ?? "", newStart: newStartMin, newDuration: Int(act.durationMin), newColorHex: act.colorHex ?? "") {
                        case .success:
                            HapticsService.success()
                        case .failure(let error):
                            HapticsService.warning()
                            errorMsg = (error as NSError).userInfo[NSLocalizedDescriptionKey] as? String ?? error.localizedDescription
                        }
                    },
                    onDragGuideUpdate: store.deleteMode ? nil : { guideY in
                        dragGuideY = guideY
                    },
                    onRequestDelete: {
                        print("TimelineView 收到删除请求 - 活动: \(act.name ?? "未知")")
                        confirmDeleteActivity = act
                        showDeleteConfirmation = true
                        print("confirmDeleteActivity 已设置为: \(confirmDeleteActivity?.name ?? "nil")")
                        print("showDeleteConfirmation 已设置为: true")
                    },
                    isDeleteMode: store.deleteMode,
                    isGlobalDragging: anyDragging,
                    onDragStateChange: { dragging in
                        anyDragging = dragging
                    }
                )
            }
        }
    }
}

// MARK: - Enhanced DropDelegate for Presets and Activities
struct PresetDropDelegate: DropDelegate {
    let store: TimePlannerStore
    @Binding var errorMsg: String?
    @Binding var dragGuideY: CGFloat?

    func dropEntered(info: DropInfo) {
        if store.deleteMode {
            dragGuideY = nil
            return
        }
        updateGuideLine(info: info)
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        if store.deleteMode {
            dragGuideY = nil
            return DropProposal(operation: .cancel)
        }
        updateGuideLine(info: info)
        return DropProposal(operation: .move) // 改为 move，支持活动重新定位
    }

    func dropExited(info: DropInfo) {
        dragGuideY = nil
    }

    func performDrop(info: DropInfo) -> Bool {
        if store.deleteMode {
            dragGuideY = nil
            return false
        }
        dragGuideY = nil
        
        let providers = info.itemProviders(for: [UTType.data])
        guard let provider = providers.first else { return false }

        provider.loadDataRepresentation(forTypeIdentifier: UTType.data.identifier) { data, _ in
            guard let data else { return }
            
            let y = max(0, min(info.location.y, AppConfig.timelineHeight))
            var minutes = AppConfig.minutes(fromY: y)
            minutes = AppConfig.snap(minutes)

            DispatchQueue.main.async {
                // 尝试解析活动拖拽（优先处理）
                if let activityPayload = try? JSONDecoder().decode(ActivityTransfer.self, from: data) {
                    guard let activity = store.activities.first(where: { $0.id == activityPayload.id }) else {
                        HapticsService.warning()
                        errorMsg = "未找到对应活动"
                        // 通知拖拽结束
                        NotificationCenter.default.post(name: NSNotification.Name("ActivityDragEnded"), object: activityPayload.id)
                        return
                    }
                    switch store.updateActivity(activity, newName: activity.name ?? "", newStart: minutes, newDuration: Int(activity.durationMin), newColorHex: activity.colorHex ?? "") {
                    case .success:
                        HapticsService.success()
                    case .failure(let err):
                        HapticsService.warning()
                        errorMsg = (err as NSError).userInfo[NSLocalizedDescriptionKey] as? String ?? err.localizedDescription
                    }
                    // 通知拖拽结束
                    NotificationCenter.default.post(name: NSNotification.Name("ActivityDragEnded"), object: activityPayload.id)
                    return
                }
                
                // 尝试解析预设拖拽
                if let presetPayload = try? JSONDecoder().decode(PresetTransfer.self, from: data) {
                    guard let preset = store.presets.first(where: { $0.id == presetPayload.id }) else {
                        HapticsService.warning()
                        errorMsg = "未找到对应预设，无法创建"
                        return
                    }
                    switch store.createFromPreset(preset, atStart: minutes) {
                    case .success:
                        HapticsService.success()
                    case .failure(let err):
                        HapticsService.warning()
                        errorMsg = (err as NSError).userInfo[NSLocalizedDescriptionKey] as? String ?? err.localizedDescription
                    }
                    return
                }
            }
        }
        return true
    }

    private func updateGuideLine(info: DropInfo) {
        let y = max(0, min(info.location.y, AppConfig.timelineHeight))
        dragGuideY = y
    }
}
