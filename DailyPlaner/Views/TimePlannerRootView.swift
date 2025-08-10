import SwiftUI

struct TimePlannerRootView: View {
    @ObservedObject var store: TimePlannerStore
    @State private var showDatePicker = false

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

                    // 时间轴区域（下一步补充实现）
                    TimelineView(store: store)
                        .frame(width: timelineW)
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
                .presentationDetents([.medium, .large])
            }
            .onChange(of: store.day) { _, _ in
                showDatePicker = false
            }
        }
    }

    private var topBar: some View {
        HStack {
            // 左侧：标题与冲突徽标
            VStack(alignment: .leading, spacing: 6) {
                Text("亲子时间规划师")
                    .font(.title3).bold()

                if store.hadConflictBefore {
                    Text("冲突进行中")
                        .font(.caption).bold()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.2))
                        .foregroundColor(.orange)
                        .clipShape(Capsule())
                        .transition(.scale.combined(with: .opacity))
                }
            }

            Spacer()

            // 右侧：日期导航（紧凑布局）
            HStack(spacing: 8) {
                Button(action: { store.prevDay() }) {
                    Image(systemName: "chevron.left")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.plain)

                Button(action: { showDatePicker = true }) {
                    HStack(spacing: 6) {
                        Text(DateHelper.formatYYYYMMDD(store.day))
                            .font(.headline)
                        Image(systemName: "calendar")
                            .font(.headline)
                    }
                    .frame(minWidth: 44, minHeight: 44)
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

