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
        let durationHeight = AppConfig.y(fromMinutes: act.durationMin)
        let cardHeight = durationHeight
        let leftX = centerX - cardWidth / 2.0

        ZStack(alignment: .topLeading) {
            // 主卡片背景 + 内容
            cardBackground(width: cardWidth, height: cardHeight)
                .highPriorityGesture(createDragGesture(startY: startY, cardHeight: cardHeight))
            cardContent()
        }
        // 明确卡片的布局边界，便于 overlay 精准定位左右上角按钮
        .frame(width: cardWidth, height: cardHeight, alignment: .topLeading)
        // 左上角：删除按钮（仅删除模式显示）
        .overlay(alignment: .topLeading) {
            if isDeleteMode {
                topLeftDeleteButton()
            }
        }
        // 右上角：编辑 + 完成（删除模式下禁用并半透明；5 分钟超短卡隐藏按钮）
        .overlay(alignment: .topTrailing) {
            if act.durationMin > 5 {
                topRightButtons(disabled: isDeleteMode)
            }
        }
        .offset(x: leftX, y: startY + dragOffset)
        .scaleEffect(isDragging ? 1.05 : 1.0)
        // 拖动时全局半透明；自身拖动或全局任意卡片拖动，均降为 0.6
        .opacity((isGlobalDragging || isDragging) ? 0.6 : 1.0)
        // 5 分钟超短卡：隐藏右上角按钮，允许轻点整卡打开编辑面板（拖动优先，非拖动状态下才触发）
        .onTapGesture {
            if !isDeleteMode && act.durationMin <= 5 && !isDragging {
                onTap()
            }
        }
        // 拖动：删除模式下内部直接短路，不会产生位移/回调
        .animation(.easeInOut(duration: 0.2), value: isDragging)
        .zIndex(isDragging ? 10 : 1)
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
        // 超短卡片（≤15 分钟）使用更小的按钮，避免拥挤与溢出
        let isCompact = act.durationMin <= 15
        let size: CGFloat = isCompact ? 20 : 26
        let iconSize: CGFloat = isCompact ? 12 : 14
        let spacing: CGFloat = isCompact ? 6 : 8
        let pad: CGFloat = isCompact ? 4 : 6

        // 仅渲染一行紧凑按钮，避免使用会铺满空间的 VStack/Spacer
        HStack(spacing: spacing) {
            // 编辑
            Button {
                if !isDragging && !disabled {
                    onTap()
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: size, height: size)
                        .shadow(radius: 0.5)
                    Image(systemName: "square.and.pencil")
                        .foregroundColor(.blue)
                        .font(.system(size: iconSize, weight: .semibold))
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
                        .frame(width: size, height: size)
                        .shadow(radius: 0.5)
                    Image(systemName: act.completed ? "trophy.fill" : "circle")
                        .foregroundColor(act.completed ? .orange : .secondary)
                        .font(.system(size: iconSize, weight: .semibold))
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .buttonStyle(.plain)
            .disabled(disabled)
            .opacity(disabled ? 0.4 : 1.0)
            .accessibilityLabel(act.completed ? "已完成" : "未完成")
        }
        .padding(pad)
    }
    
    @ViewBuilder
    private func cardContent() -> some View {
        // 超短时长采用紧凑样式，避免内容溢出并保持高度严格跟随时长
        let isCompact = act.durationMin <= 15
        VStack {
            HStack {
                VStack(alignment: .leading, spacing: isCompact ? 2 : 4) {
                    Text(act.name)
                        .font(isCompact ? .caption2.weight(.semibold) : .subheadline.weight(.semibold))
                        .lineLimit(1)
                        .strikethrough(act.completed, color: .primary.opacity(0.8))
                    if !isCompact {
                        Text("\(act.durationMin) 分钟")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }
            Spacer(minLength: 0)
        }
        .padding(isCompact ? 4 : textPadding)
    }
    
    // MARK: - 拖拽相关方法
    
    private func createDragGesture(startY: CGFloat, cardHeight: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 6, coordinateSpace: .local)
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