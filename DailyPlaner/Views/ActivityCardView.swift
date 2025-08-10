import SwiftUI
import UniformTypeIdentifiers

struct ActivityCardView: View {
    let act: ScheduledActivity
    let all: [ScheduledActivity]
    let contentWidth: CGFloat
    var onTap: () -> Void
    var onToggleComplete: () -> Void
    var onDragMove: ((Int) -> Void)? = nil
    var onDragGuideUpdate: ((CGFloat?) -> Void)? = nil
    var onRequestDelete: (() -> Void)? = nil
    var isDeleteMode: Bool = false
    // 新增：全局拖动态与回调
    var isGlobalDragging: Bool = false
    var onDragStateChange: ((Bool) -> Void)? = nil

    private let corner: CGFloat = 12
    private let textPadding: CGFloat = 8
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging = false

    var body: some View {
        // 布局尺寸（已被 LayoutHelper 调整为右侧 80% 区域）
        let layoutResult = LayoutHelper.layoutInfo(for: act, in: all, contentWidth: contentWidth)
        let cardWidth = layoutResult.width
        let centerX = layoutResult.xCenter
        let startY = AppConfig.y(fromMinutes: act.startMinFrom1700)
        let minCardHeight: CGFloat = 36
        let durationHeight = AppConfig.y(fromMinutes: act.durationMin)
        let cardHeight = max(minCardHeight, durationHeight)
        let leftX = centerX - cardWidth / 2.0

        ZStack(alignment: .topLeading) {
            // 主卡片背景
            cardBackground(width: cardWidth, height: cardHeight)
            // 左上角：删除按钮（仅删除模式）
            if isDeleteMode {
                topLeftDeleteButton()
            }
            // 右上角：编辑 + 完成（删除模式下禁用并半透明）
            topRightButtons(disabled: isDeleteMode)
            // 内容
            cardContent()
        }
        .offset(x: leftX, y: startY + dragOffset)
        .scaleEffect(isDragging ? 1.05 : 1.0)
        // 拖动时全局半透明；自身拖动或全局任意卡片拖动，均降为 0.6
        .opacity((isGlobalDragging || isDragging) ? 0.6 : 1.0)
        // 拖动：删除模式下内部直接短路，不会产生位移/回调
        .highPriorityGesture(createDragGesture(startY: startY, cardHeight: cardHeight))
        .animation(.easeInOut(duration: 0.2), value: isDragging)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(act.name)，\(act.durationMin) 分钟")
    }
    
    // MARK: - 子视图组件
    
    @ViewBuilder
    private func cardBackground(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: corner)
            .fill(Color(hex: act.colorHex) ?? Color.gray.opacity(0.3))
            .overlay(
                RoundedRectangle(cornerRadius: corner)
                    .stroke(Color(.separator), lineWidth: 0.5)
            )
            .frame(width: width, height: height)
            .opacity(act.completed ? 0.8 : 1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: act.completed)
    }

    @ViewBuilder
    private func topLeftDeleteButton() -> some View {
        Button {
            onRequestDelete?()
        } label: {
            Image(systemName: "trash.circle.fill")
                .foregroundStyle(.red)
                .font(.title2)
                .background(Circle().fill(Color.white.opacity(0.001)))
                .accessibilityLabel("删除活动 \(act.name)")
        }
        .buttonStyle(.plain)
        .padding(6)
    }
    
    @ViewBuilder
    private func topRightButtons(disabled: Bool) -> some View {
        VStack {
            HStack(spacing: 8) {
                Spacer()
                // 编辑
                Button {
                    if !isDragging && !disabled {
                        onTap()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.9))
                            .frame(width: 26, height: 26)
                            .shadow(radius: 0.5)
                        Image(systemName: "square.and.pencil")
                            .foregroundColor(.blue)
                            .font(.system(size: 14, weight: .semibold))
                    }
                }
                .buttonStyle(.plain)
                .disabled(disabled)
                .opacity(disabled ? 0.4 : 1.0)
                .accessibilityLabel("编辑")
                // 完成
                Button {
                    if !disabled {
                        onToggleComplete()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.9))
                            .frame(width: 26, height: 26)
                            .shadow(radius: 0.5)
                        Image(systemName: act.completed ? "trophy.fill" : "circle")
                            .foregroundColor(act.completed ? .orange : .secondary)
                            .font(.system(size: 14, weight: .semibold))
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .buttonStyle(.plain)
                .disabled(disabled)
                .opacity(disabled ? 0.4 : 1.0)
                .accessibilityLabel(act.completed ? "已完成" : "未完成")
            }
            Spacer()
        }
        .padding(6)
    }
    
    @ViewBuilder
    private func cardContent() -> some View {
        VStack {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(act.name)
                        .font(.subheadline.weight(.semibold)) // 与侧栏统一
                        .lineLimit(1)
                        .strikethrough(act.completed, color: .primary.opacity(0.8))
                    Text("\(act.durationMin) 分钟")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            Spacer()
        }
        .padding(textPadding)
    }
    
    // MARK: - 拖拽相关方法
    
    private func createDragGesture(startY: CGFloat, cardHeight: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 2, coordinateSpace: .local)
            .onChanged { value in
                // 删除模式下禁用拖动
                if isDeleteMode { return }
                if !isDragging {
                    isDragging = true
                    onDragStateChange?(true) // 通知全局开始拖动
                    HapticsService.lightImpact()
                }
                dragOffset = value.translation.height
                
                // 更新辅助线位置
                let newY = startY + value.translation.height
                let clampedY = max(0, min(newY, AppConfig.timelineHeight - cardHeight))
                onDragGuideUpdate?(clampedY)
            }
            .onEnded { value in
                // 删除模式下禁用拖动
                if isDeleteMode { return }
                onDragGuideUpdate?(nil) // 清除辅助线
                handleDragEnd(value: value, startY: startY, cardHeight: cardHeight)
                isDragging = false
                onDragStateChange?(false) // 通知全局结束拖动
            }
    }
    
    private func handleDragEnd(value: DragGesture.Value, startY: CGFloat, cardHeight: CGFloat) {
        // 计算新的开始时间
        let newY = startY + value.translation.height
        let maxY = AppConfig.timelineHeight - cardHeight
        let clampedY = max(0, min(newY, maxY))
        
        var newStartMin = AppConfig.minutes(fromY: clampedY)
        newStartMin = AppConfig.snap(newStartMin)
        
        // 边界检查
        if !AppConfig.isWithinBounds(start: newStartMin, duration: act.durationMin) {
            resetDragOffset()
            HapticsService.warning()
            return
        }
        
        // 如果位置没有实际变化，直接重置
        if newStartMin == act.startMinFrom1700 {
            resetDragOffset()
            return
        }
        
        // 调用移动回调
        onDragMove?(newStartMin)
        
        // 重置拖拽偏移
        resetDragOffset()
    }
    
    private func resetDragOffset() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            dragOffset = 0
        }
    }
}