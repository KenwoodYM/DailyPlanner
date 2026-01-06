import SwiftUI
import UniformTypeIdentifiers

struct CardSidebar: View {
    @ObservedObject var store: TimePlannerStore
    let width: CGFloat
    @State private var showingAddPreset = false
    @State private var errorMsg: String?
    @State private var confirmDeletePreset: ActivityPreset?
    @State private var showDeletePresetConfirmation = false
    @State private var editingPreset: ActivityPreset?
    @ObservedObject private var localization = EmbeddedLocalizationService.shared

    private var itemSize: CGSize {
        // 设备适配规格
        if UIDevice.current.userInterfaceIdiom == .pad {
            let isLandscape = UIScreen.main.bounds.width > UIScreen.main.bounds.height
            return isLandscape ? CGSize(width: 100, height: 65) : CGSize(width: 90, height: 60)
        } else {
            return CGSize(width: 80, height: 60) // iPhone 横屏
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            // 标题 + 编辑模式开关 + 添加按钮
            HStack(spacing: 4) {
                Text("preset_cards".embeddedLocalized)
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8) // 允许字体缩小以适应空间
                Spacer()
                // 编辑模式开关（根据模式显示不同图标）
                Button {
                    withAnimation(.easeIn(duration: 0.15)) {
                   
                        store.deleteMode.toggle()
                    }
                    HapticsService.lightImpact()
                } label: {
                  //  Image(systemName: store.deleteMode ? "arrow.uturn.left.circle.fill" : "square.and.pencil.circle")
                    Image(systemName: store.deleteMode ? "arrow.uturn.left.circle.fill" : "square.and.pencil")
                          .foregroundColor(store.deleteMode ? .blue : .secondary)
                        .font(.title3)
                        .frame(width: 40, height: 40) // 减小按钮尺寸
                        .accessibilityLabel(store.deleteMode ? "exit_edit_mode".embeddedLocalized : "enter_edit_mode".embeddedLocalized)
                }
                // 添加按钮（打开添加面板）
                Button {
                    showingAddPreset = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(.blue)
                        .frame(width: 40, height: 40) // 减小按钮尺寸
                        .accessibilityLabel("add_card".embeddedLocalized)
                }
            }
            .padding(.horizontal, 8) // 减小水平内边距
            .padding(.top, 12)

            ScrollView {
                // 两列网格，保证触控目标 >=44pt
                let columns = [
                    GridItem(.flexible(minimum: itemSize.width), spacing: 12),
                    GridItem(.flexible(minimum: itemSize.width), spacing: 12)
                ]
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(store.presets.sorted(by: { $0.sortIndex < $1.sortIndex }), id: \.id) { preset in
                        presetItem(preset)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
            }
        }
        .frame(maxWidth: width, maxHeight: .infinity, alignment: .top)
        .alert(isPresented: Binding(get: { errorMsg != nil }, set: { if !$0 { errorMsg = nil } })) {
            Alert(title: Text(errorMsg ?? ""))
        }
        // 使用 AddPresetSheet
        .sheet(isPresented: $showingAddPreset) {
            AddPresetSheet(store: store, isPresented: $showingAddPreset)
        }
        // 预设编辑面板
        .sheet(item: $editingPreset) { preset in
            PresetEditorSheet(preset: preset, store: store, isPresented: Binding(
                get: { editingPreset != nil },
                set: { if !$0 { editingPreset = nil } }
            ))
        }
        // 预设删除确认
        .background {
                if #available(iOS 16.0, *) {
                    // iOS 16及以上使用confirmationDialog
                    Color.clear
                        .confirmationDialog(
                            Text("confirm_delete_preset".embeddedLocalized),
                            isPresented: $showDeletePresetConfirmation
                        ) {
                            Button("delete".embeddedLocalized, role: .destructive) {
                                if let preset = confirmDeletePreset {
                                    store.deletePreset(preset)
                                    HapticsService.success()
                                }
                                // 重置状态
                                confirmDeletePreset = nil
                            }
                            Button("cancel".embeddedLocalized, role: .cancel) {
                                // 重置状态
                                confirmDeletePreset = nil
                            }
                        } message: {
                            Text(confirmDeletePreset?.name ?? "")
                        }
                } else {
                    // iOS 15使用actionSheet
                    Color.clear
                        .actionSheet(isPresented: $showDeletePresetConfirmation) {
                            ActionSheet(
                                title: Text("confirm_delete_preset".embeddedLocalized),
                                message: Text(confirmDeletePreset?.name ?? ""),
                                buttons: [
                                    .destructive(Text("delete".embeddedLocalized)) {
                                        if let preset = confirmDeletePreset {
                                            store.deletePreset(preset)
                                            HapticsService.success()
                                        }
                                        // 重置状态
                                        confirmDeletePreset = nil
                                    },
                                    .cancel({
                                        // 重置状态
                                        confirmDeletePreset = nil
                                    })
                                ]
                            )
                        }
                }
            }
    }

    @ViewBuilder
    private func presetItem(_ preset: ActivityPreset) -> some View {
        let size = itemSize
        let dur = preset.defaultDurationMin
        let cardColor = Color(hex: preset.colorHex ?? "#FFB6C1") ?? .gray.opacity(0.25)
        
        // 主卡片内容 - 完全基于圆角矩形构建
        ZStack {
            // 背景层 - 确保完全填充圆角区域
            RoundedRectangle(cornerRadius: 12)
                .fill(cardColor)
            
            // 边框层
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.separator), lineWidth: 0.5)
            
            // 内容层
            VStack(spacing: 6) {
                Spacer().frame(height: 6)
                Text(preset.name ?? "")
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .foregroundColor(.primary)
                Text("\(dur) " + "minutes".embeddedLocalized)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Spacer(minLength: 0)
            }
            .padding(6)
            
            // 编辑模式按钮 - 只在删除模式下显示
            if store.deleteMode {
                VStack {
                    HStack {
                        HStack(spacing: 4) {
                            Button {
                                editingPreset = preset
                            } label: {
                                Image(systemName: "square.and.pencil")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.blue)
                                    .padding(3)
                                    .background(.ultraThinMaterial, in: Circle())
                            }
                            .buttonStyle(.plain)
                            
                            Button(action: {
                                confirmDeletePreset = preset
                                showDeletePresetConfirmation = true
                            }) {
                                Image(systemName: "trash.circle.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(.red)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(String(format: "delete_preset_title".embeddedLocalized, preset.name ?? ""))
                        }
                        .padding(4)
                        Spacer()
                    }
                    Spacer()
                }
            }
        }
        .frame(width: size.width, height: size.height)
        // 使用 mask 确保视图被正确裁剪
        .mask(RoundedRectangle(cornerRadius: 12))
        // 将视图渲染为单一图层
        .drawingGroup()
        // 明确指定拖拽预览的形状 - iOS 15+ API，这是解决白色圆角的关键
        .contentShape(.dragPreview, RoundedRectangle(cornerRadius: 12))
        // 统一透明度
        .opacity(0.75)
        // 删除模式禁用拖拽
        .modifier(DraggableWhenEnabled(enabled: !store.deleteMode,
                                       transfer: PresetTransfer(preset: preset),
                                       size: size,
                                       colorHex: preset.colorHex ?? "#FFB6C1",
                                       title: preset.name ?? ""))
        // 点击区域形状
        .contentShape(.interaction, RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel({
            let presetText = "preset".embeddedLocalized
            let nameText = preset.name ?? ""
            let minutesText = "minutes".embeddedLocalized
            return "\(presetText) \(nameText), \(dur) \(minutesText)"
        }())
    }
}

// 辅助：仅在 enabled 时附加 .onDrag，使用自定义预览避免白色圆角问题
private struct DraggableWhenEnabled<T: Codable>: ViewModifier {
    let enabled: Bool
    let transfer: T
    let size: CGSize
    let colorHex: String
    let title: String

    @State private var isDragging = false

    func body(content: Content) -> some View {
        if enabled {
            content
                .onDrag {
                    isDragging = true
                    HapticsService.lightImpact()
                    // 发送通知，让 TimelineView 知道开始拖拽
                    NotificationCenter.default.post(name: NSNotification.Name("PresetDragStarted"), object: transfer)
                    let data = try! JSONEncoder().encode(transfer)
                    let itemProvider = NSItemProvider()
                    itemProvider.registerDataRepresentation(forTypeIdentifier: UTType.data.identifier, visibility: .all) { completion in
                        completion(data, nil)
                        return nil
                    }
                    return itemProvider
                } preview: {
                    // 自定义拖拽预览 - 使用纯色圆角矩形避免白色角落
                    DragPreviewCard(title: title, colorHex: colorHex, size: size)
                }
                .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("PresetDragEnded"))) { _ in
                    isDragging = false
                }
        } else {
            content
        }
    }
}

// 拖拽预览卡片 - 简洁圆角设计，避免白色边角
private struct DragPreviewCard: View {
    let title: String
    let colorHex: String
    let size: CGSize
    
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(hex: colorHex) ?? Color.gray)
            .frame(width: size.width, height: size.height)
            .overlay(
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
            )
            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}
