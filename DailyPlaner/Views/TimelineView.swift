import SwiftUI
import UniformTypeIdentifiers

struct TimelineView: View {
    @ObservedObject var store: TimePlannerStore
    @State private var editingAct: ScheduledActivity?
    @State private var confirmDeleteActivity: ScheduledActivity?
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
                CardEditorSheet(act: act, store: store).presentationDetents([.fraction(0.8), .large])
            }
            .alert(isPresented: Binding(get: { errorMsg != nil }, set: { if !$0 { errorMsg = nil } })) {
                Alert(title: Text(errorMsg ?? ""))
            }
            // 活动删除确认（iOS17：titleVisibility 需在 presenting 之前）
            .confirmationDialog(
                "确认删除该活动？",
                isPresented: Binding(
                    get: { confirmDeleteActivity != nil },
                    set: { if !$0 { confirmDeleteActivity = nil } }
                ),
                titleVisibility: .visible,
                presenting: confirmDeleteActivity
            ) { act in
                Button("删除", role: .destructive) {
                    store.deleteActivity(act)
                    HapticsService.success()
                }
            } message: { act in
                Text(act.name ?? "")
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
                .fontWeight(.medium)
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

            // 整点标签
            ForEach(0...AppConfig.totalMinutes / 60, id: \.self) { idx in
                let m = idx * 60
                let y = AppConfig.y(fromMinutes: m)
                HStack(spacing: 6) {
                    Text(AppConfig.hourLabel(atMinute: m))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 2)
                        .padding(.horizontal, 6)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                    Spacer()
                }
                .frame(width: width, alignment: .leading)
                .offset(y: y - 10) // 微调到线附近
            }
            
            // 固定参照线：17:30 活动开始
            let activityStartY = AppConfig.y(fromMinutes: AppConfig.activityStartTime)
            ZStack {
                // 参考线
                Rectangle()
                    .fill(Color.blue.opacity(0.7))
                    .frame(width: width, height: 1)
                    .position(x: width / 2, y: activityStartY)
                
                // 标签
                Text("活动开始")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue)
                    .clipShape(Capsule())
                    .position(x: 60, y: activityStartY)
            }
            
            // 固定参照线：22:00 睡觉时间
            let bedtimeY = AppConfig.y(fromMinutes: AppConfig.bedtimeTime)
            ZStack {
                // 参考线
                Rectangle()
                    .fill(Color.purple.opacity(0.7))
                    .frame(width: width, height: 1)
                    .position(x: width / 2, y: bedtimeY)
                
                // 标签
                Text("睡觉时间")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.purple)
                    .clipShape(Capsule())
                    .position(x: 60, y: bedtimeY)
            }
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
                        confirmDeleteActivity = act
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
