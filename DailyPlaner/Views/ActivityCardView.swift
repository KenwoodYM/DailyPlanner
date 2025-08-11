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
        // 左上角：编辑+删除（编辑模式显示）
        .overlay(alignment: .topLeading) {
            if isDeleteMode {
                HStack(spacing: 6) {
                    // 编辑
                    Button {
                        if !isDragging {
                            onTap()
                        }
                    } label: {
                        Image(systemName: "square.and.pencil")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.blue)
                            .padding(4)
                            .background(.thinMaterial, in: Circle())
                    }
                    .buttonStyle(.plain)
                    // 删除
                    Button {
                        onRequestDelete?()
                    } label: {
                        Image(systemName: "trash.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.red)
                            .background(Circle().fill(Color.white.opacity(0.001)))
                    }
                    .buttonStyle(.plain)
                }
                .padding(6)
            }
        }
        // 右上角：仅完成按钮（编辑按钮迁移到左上角编辑模式中）
        .overlay(alignment: .topTrailing) {
            let isUltra = act.durationMin <= 5
            let isCompact = act.durationMin <= 15 && !isUltra
            let size: CGFloat = isUltra ? 18 : (isCompact ? 20 : 26)
            let iconSize: CGFloat = isUltra ? 10 : (isCompact ? 12 : 14)
            Button {
                onToggleComplete()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: size, height: size)
                        .shadow(radius: 0.5)
                    Image(systemName: act.completed ? "trophy.fill" : "circle")
                        .foregroundColor(act.completed ? .orange : .secondary)
                        .font(.system(size: iconSize, weight: .semibold))
                }
            }
            .buttonStyle(.plain)
            .padding(isUltra ? 3 : (isCompact ? 4 : 6))
        }
        .offset(x: leftX, y: startY + dragOffset)
        .scaleEffect(isDragging ? 1.05 : 1.0)
        // 卡片统一透明度 75%
        .opacity(0.75)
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
            .opacity(1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: act.completed)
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
                // 编辑模式下或回调为空时禁用拖动
                if isDeleteMode || onDragMove == nil { return }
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
                // 编辑模式下或回调为空时禁用拖动
                if isDeleteMode || onDragMove == nil { return }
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