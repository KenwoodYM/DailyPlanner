import SwiftUI

struct TimePlannerRootView: View {
    @ObservedObject var store: TimePlannerStore
    @ObservedObject private var localizationService = EmbeddedLocalizationService.shared
    @State private var showDatePicker = false
    @State private var isEditingTitle = false
    @State private var showAbout = false
    @State private var showHelp = false
    
    private var customTitle: String {
        localizationService.localized("app_title")
    }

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

                    // Timeline area
                    TimelineView(store: store)
                        .frame(width: timelineW)
                }
                .onDrop(of: [.data], isTargeted: .constant(false)) { providers, location in
                    // Send notification to reset drag state regardless of drop success
                    // This ensures drag state is cleaned up to avoid cards staying hidden
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(name: NSNotification.Name("PresetDragEnded"), object: nil)
                        NotificationCenter.default.post(name: NSNotification.Name("ActivityDragEnded"), object: nil)
                    }
                    
                    // Return false to allow child views (like TimelineView) to handle the drop event
                    return false
                }
            }
            .sheet(isPresented: $showDatePicker) {
                DatePicker(
                    localizationService.localized("choose_date"),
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
            // 庆祝动画覆盖层 - 当全部任务完成时显示
            .overlay {
                if store.showCelebration {
                    CelebrationView(
                        isPresented: $store.showCelebration,
                        message: store.celebrationMessage
                    )
                    .transition(.opacity)
                }
            }
        }
    }

    private var topBar: some View {
        HStack {
            // Left: Title and conflict badge
            VStack(alignment: .leading, spacing: 6) {
                Group {
                    if isEditingTitle {
                        TextField(localizationService.localized("app_title"), text: .constant(customTitle))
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
                .accessibilityHint(isEditingTitle ? "hint_tap_to_edit".localized : "hint_tap_to_edit".localized)

                if store.hadConflictBefore {
                    Text(localizationService.localized("conflict_status"))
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

            // Right: Help, About, and date navigation (compact layout)
            HStack(spacing: 8) {
                // Help button
                Button(action: { showHelp = true }) {
                    Image(systemName: "questionmark.circle")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.plain)
                
                // About button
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
                            .font(.subheadline) // Use smaller font
                            .lineLimit(1) // Ensure no line wrapping
                        Image(systemName: "calendar")
                            .font(.subheadline) // Use smaller font
                    }
                    .frame(minWidth: 44, minHeight: 44)
                    .fixedSize() // Prevent automatic size adjustment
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

