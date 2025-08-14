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

    var body: some View {
        // 布局尺寸（已被 LayoutHelper 调整为右侧 80% 区域）
        let layoutResult = LayoutHelper.layoutInfo(for: act, in: all, contentWidth: contentWidth)
        let cardWidth = layoutResult.width
        let centerX = layoutResult.xCenter
        let startY = AppConfig.y(fromMinutes: Int(act.startMinFrom1700))
        let durationHeight = AppConfig.y(fromMinutes: Int(act.durationMin))
        let cardHeight = durationHeight
        let leftX = centerX - cardWidth / 2.0

        ZStack(alignment: .topLeading) {
            // 主卡片背景 + 内容
            cardBackground(width: cardWidth, height: cardHeight)
            cardContent()
        }
        // 明确卡片的布局边界，便于 overlay 精准定位左右上角按钮
        .frame(width: cardWidth, height: cardHeight, alignment: .topLeading)
        // 使用 draggable 替代手势，参照左侧拖拽方式
        .modifier(ActivityDraggableModifier(
            enabled: !isDeleteMode && onDragMove != nil,
            activity: act,
            onDragMove: onDragMove,
            onDragGuideUpdate: onDragGuideUpdate,
            onDragStateChange: onDragStateChange
        ))
        // 左上角：编辑+删除（编辑模式显示）
        .overlay(alignment: .topLeading) {
            if isDeleteMode {
                HStack(spacing: 6) {
                    // 编辑
                    Button {
                        onTap()
                    } label: {
                        Image(systemName: "square.and.pencil")
                            .font(.system(size: 14, weight: .semibold))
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
                            //.font(.title2)
                            .font(.system(size: 14))
                            .foregroundStyle(.red)
                            .background(Circle().fill(Color.white.opacity(0.001)))
                    }
                    .buttonStyle(.plain)
                }
                .offset(x: -10, y: -10)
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
        .offset(x: leftX, y: startY)
        // 卡片统一透明度 75%
        .opacity(0.75)
        // 5 分钟超短卡：隐藏右上角按钮，允许轻点整卡打开编辑面板（拖动优先，非拖动状态下才触发）
        .onTapGesture {
            if !isDeleteMode && act.durationMin <= 5 {
                onTap()
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(act.name ?? "")，\(act.durationMin) 分钟")
    }
    
    // MARK: - 子视图组件
    
    @ViewBuilder
    private func cardBackground(width: CGFloat, height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: corner)
            .fill(Color(hex: act.colorHex ?? "#FFB6C1") ?? Color.gray.opacity(0.3))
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
        let isMini = act.durationMin <= 20 && act.durationMin >= 10
        let isCompact = act.durationMin < 10
        
        if isMini {
            miniCardContent(isCompact: isCompact)
        } else if isCompact {
            compactCardContent(isCompact: isCompact)
        } else {
            normalCardContent(isCompact: isCompact)
        }
    }
    
    @ViewBuilder
    private func miniCardContent(isCompact: Bool) -> some View {
        HStack(alignment: .top, spacing: isCompact ? 2 : 4) {
            Text(act.name ?? "")
                .font(isCompact ? .caption2.weight(.semibold) : .subheadline.weight(.semibold))
                .lineLimit(1)
                .strikethrough(act.completed, color: .primary.opacity(0.8))
                .offset(y: -5)
            
            Text("\(act.durationMin) 分钟")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Spacer(minLength: 0)
        }
        .padding(isCompact ? 4 : textPadding)
    }
    
    @ViewBuilder
    private func compactCardContent(isCompact: Bool) -> some View {
        VStack(alignment: .leading, spacing: isCompact ? 2 : 4) {
            Text(act.name ?? "")
                .font(isCompact ? .caption2.weight(.semibold) : .subheadline.weight(.semibold))
                .lineLimit(1)
                .strikethrough(act.completed, color: .primary.opacity(0.8))
                .offset(y: -5)
            
            Spacer(minLength: 0)
        }
        .padding(isCompact ? 4 : textPadding)
    }
    
    @ViewBuilder
    private func normalCardContent(isCompact: Bool) -> some View {
        VStack(alignment: .leading, spacing: isCompact ? 2 : 4) {
            Text(act.name ?? "")
                .font(isCompact ? .caption2.weight(.semibold) : .subheadline.weight(.semibold))
                .lineLimit(1)
                .strikethrough(act.completed, color: .primary.opacity(0.8))
            
            Spacer(minLength: 0)
            
            Text("\(act.durationMin) 分钟")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(isCompact ? 4 : textPadding)
    }
}

// MARK: - 新的拖拽修饰符，参照左侧拖拽方式
private struct ActivityDraggableModifier: ViewModifier {
    let enabled: Bool
    let activity: ScheduledActivity
    let onDragMove: ((Int) -> Void)?
    let onDragGuideUpdate: ((CGFloat?) -> Void)?
    let onDragStateChange: ((Bool) -> Void)?
    
    @State private var isDragging = false
    
    func body(content: Content) -> some View {
        if enabled {
            content
                    .opacity(1.0) // 拖动时不隐藏原卡片
                .animation(.easeInOut(duration: 0.1), value: isDragging)
                .onTapGesture {
                    // 确保任何点击都会重置拖拽状态
                    if isDragging {
                        isDragging = false
                        onDragStateChange?(false)
                    }
                }
                .draggable(ActivityTransfer(activity: activity)) {
                    // 拖拽预览（保持与原始卡片一致的样式）
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: activity.colorHex ?? "#FFB6C1") ?? Color.gray.opacity(0.3))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(.separator), lineWidth: 0.5)
                        )
                        .frame(width: 120, height: 60) // 保持与现有预览相同的固定尺寸
                        .overlay(
                            // 预览内容：显示名称和时长，使其更像实际卡片
                            VStack(spacing: 2) {
                                Text(activity.name ?? "")
                                    .foregroundColor(.primary)
                                    .font(.subheadline.weight(.semibold))
                                    .lineLimit(1)
                                Text("\(activity.durationMin) 分钟")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                            .padding(6)
                        )
                        .allowsHitTesting(false) // 禁用拖拽预览的交互，避免干扰
                        .onAppear {
                            // 预览出现=开始拖拽，隐藏源视图并透传状态
                            isDragging = true
                            onDragStateChange?(true)
                            HapticsService.lightImpact()
                        }
                        .onDisappear {
                            // 预览消失=结束拖拽，恢复源视图并透传状态
                            DispatchQueue.main.async {
                                isDragging = false
                                onDragStateChange?(false)
                            }
                        }
                }
                .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("ActivityDragEnded"))) { _ in
                    // 确保拖拽结束时重置状态
                    DispatchQueue.main.async {
                        isDragging = false
                        onDragStateChange?(false)
                    }
                }
                .onAppear {
                    // 确保初始状态正确
                    if isDragging {
                        isDragging = false
                        onDragStateChange?(false)
                    }
                }
        } else {
            content
        }
    }
}
