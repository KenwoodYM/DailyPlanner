import SwiftUI
import UniformTypeIdentifiers

struct CardSidebar: View {
    @ObservedObject var store: TimePlannerStore
    let width: CGFloat
    @State private var showingAddPreset = false
    @State private var errorMsg: String?
    @State private var confirmDeletePreset: ActivityPreset?
    @State private var editingPreset: ActivityPreset?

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
            HStack(spacing: 10) {
                Text("预设卡片")
                    .font(.headline)
                Spacer()
                // 编辑模式开关（根据模式显示不同图标）
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        store.deleteMode.toggle()
                    }
                    HapticsService.lightImpact()
                } label: {
                    Image(systemName: store.deleteMode ? "arrow.uturn.left.circle.fill" : "square.and.pencil.circle")
                        .foregroundStyle(store.deleteMode ? .blue : .secondary)
                        .font(.title3)
                        .accessibilityLabel(store.deleteMode ? "退出编辑模式" : "进入编辑模式")
                }
                // 添加按钮（打开添加面板）
                Button {
                    showingAddPreset = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.blue)
                        .accessibilityLabel("添加卡片")
                }
            }
            .padding(.horizontal, 12)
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
                .presentationDetents([.fraction(0.65), .large])
        }
        // 预设编辑面板
        .sheet(item: $editingPreset) { preset in
            PresetEditorSheet(preset: preset, store: store, isPresented: Binding(
                get: { editingPreset != nil },
                set: { if !$0 { editingPreset = nil } }
            ))
            .presentationDetents([.fraction(0.65), .large])
        }
        // 预设删除确认（iOS17：titleVisibility 在 presenting 之前）
        .confirmationDialog(
            "确认删除该预设？",
            isPresented: Binding(
                get: { confirmDeletePreset != nil },
                set: { if !$0 { confirmDeletePreset = nil } }
            ),
            titleVisibility: .visible,
            presenting: confirmDeletePreset
        ) { preset in
            Button("删除", role: .destructive) {
                store.deletePreset(preset)
                HapticsService.success()
            }
        } message: { preset in
            Text(preset.name)
        }
    }

    @ViewBuilder
    private func presetItem(_ preset: ActivityPreset) -> some View {
        let size = itemSize
        let dur = preset.defaultDurationMin ?? 30
        
        // 使用 RoundedRectangle 作为基础视图，不使用 clipShape
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(hex: preset.colorHex) ?? .gray.opacity(0.25))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.separator), lineWidth: 0.5)
            )
            .frame(width: size.width, height: size.height)
            .overlay(
                VStack(spacing: 6) {
                    Spacer().frame(height: 6) // 为左上角按钮留空间
                    Text(preset.name)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .foregroundColor(.primary)
                    Text("\(dur) 分钟")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 0)
                }
                .padding(6)
            )
            .overlay(
                // 编辑模式下的按钮
                Group {
                    if store.deleteMode {
                        HStack(spacing: 4) {
                            // 编辑按钮
                            Button {
                                editingPreset = preset
                            } label: {
                                Image(systemName: "square.and.pencil")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.blue)
                                    .padding(3)
                                    .background(.thinMaterial, in: Circle())
                            }
                            .buttonStyle(.plain)
                            
                            // 删除按钮
                            Button {
                                confirmDeletePreset = preset
                            } label: {
                                Image(systemName: "trash.circle.fill")
                                    .foregroundStyle(.red)
                                    .font(.system(size: 14))
                                    .background(Circle().fill(Color.white.opacity(0.001)))
                                    .accessibilityLabel("删除预设 \(preset.name)")
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(4)
                        .offset(x: -10, y: -10)
                    }
                },
                alignment: .topLeading
            )
            // 统一透明度 75%
            .opacity(0.75)
            // 删除模式禁用拖拽；正常模式启用拖拽创建副本
            .modifier(DraggableWhenEnabled(enabled: !store.deleteMode,
                                           transfer: PresetTransfer(preset: preset),
                                           size: size,
                                           colorHex: preset.colorHex,
                                           title: preset.name))
            .contentShape(RoundedRectangle(cornerRadius: 12)) // 确保可点击区域为圆角矩形
            .accessibilityElement(children: .combine)
            .accessibilityLabel("预设 \(preset.name)，\(dur) 分钟")
    }
}

// 辅助：仅在 enabled 时附加 .draggable
private struct DraggableWhenEnabled<T: Transferable>: ViewModifier {
    let enabled: Bool
    let transfer: T
    let size: CGSize
    let colorHex: String
    let title: String

    @State private var isDragging = false // 新增：跟踪拖拽状态

    func body(content: Content) -> some View {
        if enabled {
            content
                .opacity(isDragging ? 0.0 : 1.0) // 拖拽时隐藏原始卡片
                .animation(.easeInOut(duration: 0.1), value: isDragging) // 添加动画
                .draggable(transfer) {
                    // 拖拽预览 - 保持与原始卡片一致的样式
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: colorHex) ?? .gray.opacity(0.25))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(.separator), lineWidth: 0.5)
                        )
                        .frame(width: size.width, height: size.height)
                        .overlay(
                            VStack(spacing: 6) {
                                Text(title)
                                    .font(.subheadline.weight(.semibold))
                                    .lineLimit(1)
                                    .foregroundColor(.primary)
                                Text("30 分钟")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            .padding(6)
                        )
                }
                .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("PresetDragEnded"))) { _ in
                    isDragging = false // 拖拽结束时重置状态
                }
        } else {
            content
        }
    }
}
