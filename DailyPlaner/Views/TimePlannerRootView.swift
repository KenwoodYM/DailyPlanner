import SwiftUI

struct TimePlannerRootView: View {
    @ObservedObject var store: TimePlannerStore
    @State private var showDatePicker = false
    @State private var isEditingTitle = false
    @State private var customTitle = "亲子时间规划师"
    @State private var showAbout = false
    @State private var showHelp = false

    var body: some View {
        GeometryReader { proxy in
            let totalW = proxy.size.width
            let totalH = proxy.size.height
            let sidebarW = AppConfig.cardSidebarWidth(for: totalW, totalHeight: totalH)
            let timelineW = max(0, totalW - sidebarW)

            VStack(spacing: 0) {
                topBar
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)

                Divider()

                HStack(spacing: 0) {
                    CardSidebar(store: store, width: sidebarW)
                        .frame(width: sidebarW)
                        .background(Color(.systemGroupedBackground))

                    Divider()

                    // 时间轴区域
                    TimelineView(store: store)
                        .frame(width: timelineW)
                }
                .onDrop(of: [.data], isTargeted: .constant(false)) { providers, location in
                    // 无论拖放操作是否成功，都发送通知以重置左右两侧卡片的拖拽状态
                    // 这是为了确保拖拽状态被清理，避免原始卡片一直隐藏
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(name: NSNotification.Name("PresetDragEnded"), object: nil)
                        NotificationCenter.default.post(name: NSNotification.Name("ActivityDragEnded"), object: nil)
                    }
                    
                    // 返回 false，允许子视图（如 TimelineView）中的其他 onDrop 修饰符继续处理此事件
                    return false
                }
            }
            .sheet(isPresented: $showDatePicker) {
                DatePicker(
                    "选择日期",
                    selection: Binding(
                        get: { store.day },
                        set: { store.day = DateHelper.startOfLocalDay($0) }
                    ),
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .padding()
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
            .sheet(isPresented: $showHelp) {
                HelpView()
            }
            .onChange(of: store.day) { _ in
                showDatePicker = false
            }
        }
    }

    private var topBar: some View {
        HStack {
            // 左侧：标题与冲突徽标
            VStack(alignment: .leading, spacing: 6) {
                Group {
                    if isEditingTitle {
                        TextField("标题", text: $customTitle)
                            .font(.title3)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .onSubmit {
                                isEditingTitle = false
                            }
                    } else {
                        Text(customTitle)
                            .font(.title3)
                            .onTapGesture {
                                isEditingTitle = true
                            }
                    }
                }
                .accessibilityHint(isEditingTitle ? "点击返回完成编辑" : "点击可编辑标题")

                if store.hadConflictBefore {
                    Text("冲突进行中")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.2))
                        .foregroundColor(.orange)
                        .clipShape(Capsule())
                        .transition(.scale.combined(with: .opacity))
                }
            }

            Spacer()

            // 右侧：帮助、关于和日期导航（紧凑布局）
            HStack(spacing: 8) {
                // 帮助按钮
                Button(action: { showHelp = true }) {
                    Image(systemName: "questionmark.circle")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.plain)
                
                // 关于按钮
                Button(action: { showAbout = true }) {
                    Image(systemName: "info.circle")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.plain)

                Button(action: { store.prevDay() }) {
                    Image(systemName: "chevron.left")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.plain)

                Button(action: { showDatePicker = true }) {
                    HStack(spacing: 6) {
                        Text(DateHelper.formatYYYYMMDD(store.day))
                            .font(.subheadline) // 使用较小的字体
                            .lineLimit(1) // 确保不换行
                        Image(systemName: "calendar")
                            .font(.subheadline) // 使用较小的字体
                    }
                    .frame(minWidth: 44, minHeight: 44)
                    .fixedSize() // 防止自动调整大小
                }
                .buttonStyle(.plain)

                Button(action: { store.nextDay() }) {
                    Image(systemName: "chevron.right")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

