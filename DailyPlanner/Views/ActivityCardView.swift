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
        // 使用 onDrag 替代 draggable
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
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .buttonStyle(.plain)
                    // 删除
                    Button {
                        print("删除按钮被点击 - 活动: \(act.name ?? "未知")")
                        onRequestDelete?()
                    } label: {
                        Image(systemName: "trash.circle.fill")
                            //.font(.title2)
                            .font(.system(size: 14))
                            .foregroundColor(.red)
                            .background(Circle().fill(Color.white.opacity(0.001)))
                    }
                    .buttonStyle(.plain)
                }
                .padding(4)
                .offset(x: -10, y: -10)
            }
        }
        // 右上角：完成按钮（增大触控目标适合儿童操作）
        .overlay(alignment: .topTrailing) {
            let isUltra = act.durationMin <= 5
            let isCompact = act.durationMin <= 15 && !isUltra
            
            // 增大触控目标到 44pt（Apple 推荐最小值）
            let touchSize: CGFloat = 44
            let iconSize: CGFloat = 22 // 更大的图标
            
            Button {
                onToggleComplete()
            } label: {
                ZStack {
                    // 触控区域背景
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 32, height: 32)
                        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                    
                    // 完成图标 - 使用更醒目的样式
                    Image(systemName: act.completed ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: iconSize, weight: .medium))
                        .foregroundColor(act.completed ? .green : .gray.opacity(0.5))
                        .scaleEffect(act.completed ? 1.1 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: act.completed)
                }
                .frame(width: touchSize, height: touchSize) // 确保 44pt 触控目标
            }
            .buttonStyle(.plain)
            .offset(x: 8, y: isUltra ? -16 : (isCompact ? -8 : -4))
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
            ZStack {
                Text(act.name ?? "")
                    .font(isCompact ? .caption2.weight(.semibold) : .subheadline.weight(.semibold))
                    .lineLimit(1)
                    .offset(y: -5)
                if act.completed {
                    Rectangle()
                        .fill(Color.primary.opacity(0.8))
                        .frame(height: 1)
                        .padding(.horizontal, 2)
                        .offset(y: -5)
                }
                else{
                   // Text("\(act.durationMin) 分钟")
                     //    .font(.caption)
                      //   .foregroundColor(.secondary)
                }
            }
            
         
            
            Spacer(minLength: 0)
        }
        .padding(isCompact ? 4 : textPadding)
    }
    
    @ViewBuilder
    private func compactCardContent(isCompact: Bool) -> some View {
        VStack(alignment: .leading, spacing: isCompact ? 2 : 4) {
            ZStack {
                Text(act.name ?? "")
                    .font(isCompact ? .caption2.weight(.semibold) : .subheadline.weight(.semibold))
                    .lineLimit(1)
                    .offset(y: -5)
                if act.completed {
                    Rectangle()
                        .fill(Color.primary.opacity(0.8))
                        .frame(height: 1)
                        .padding(.horizontal, 2)
                        .offset(y: -5)
                }
            }
            
            Spacer(minLength: 0)
        }
        .padding(isCompact ? 4 : textPadding)
    }
    
    @ViewBuilder
    private func normalCardContent(isCompact: Bool) -> some View {
        VStack(alignment: .leading, spacing: isCompact ? 2 : 4) {
            ZStack {
                Text(act.name ?? "")
                    .font(isCompact ? .caption2.weight(.semibold) : .subheadline.weight(.semibold))
                    .lineLimit(1)
                
                if act.completed {
                    Rectangle()
                        .fill(Color.primary.opacity(0.8))
                        .frame(height: 1)
                        .padding(.horizontal, 2)
                }
            }
            
            Spacer(minLength: 0)
            
            Text("\(act.durationMin) 分钟")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(isCompact ? 4 : textPadding)
    }
}

// MARK: - 新的拖拽修饰符，使用 onDrag 替代 draggable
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
                .onTapGesture {
                    // 确保任何点击都会重置拖拽状态
                    if isDragging {
                        isDragging = false
                        onDragStateChange?(false)
                    }
                }
                .onDrag {
                    isDragging = true
                    onDragStateChange?(true)
                    HapticsService.lightImpact()
                    // 发送通知，让 TimelineView 知道开始拖拽
                    let transfer = ActivityTransfer(activity: activity)
                    NotificationCenter.default.post(name: NSNotification.Name("ActivityDragStarted"), object: transfer)
                    let data = try! JSONEncoder().encode(transfer)
                    let itemProvider = NSItemProvider()
                    itemProvider.registerDataRepresentation(forTypeIdentifier: UTType.data.identifier, visibility: .all) { completion in
                        completion(data, nil)
                        return nil
                    }
                    return itemProvider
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
