import SwiftUI
import SwiftData

struct CardEditorSheet: View {
    let act: ScheduledActivity
    @ObservedObject var store: TimePlannerStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var name: String
    @State private var start: Int
    @State private var duration: Int
    @State private var colorHex: String
    @State private var showDeleteConfirm = false
    @State private var errorMsg: String?
    @State private var durationValue: Double = 30
    private var durationInt: Int {
        let snapped = Int(round(durationValue / Double(AppConfig.durationStep))) * AppConfig.durationStep
        return max(AppConfig.minDuration, min(AppConfig.maxDuration, snapped))
    }

    init(act: ScheduledActivity, store: TimePlannerStore) {
        self.act = act
        self.store = store
        _name = State(initialValue: act.name)
        _start = State(initialValue: act.startMinFrom1700)
        _duration = State(initialValue: act.durationMin)
        _durationValue = State(initialValue: Double(act.durationMin))
        _colorHex = State(initialValue: act.colorHex)
    }

    var body: some View {
        NavigationView {
            VStack {
                Text("调试：编辑页面已加载 - \(act.name)")
                    .foregroundColor(.red)
                    .padding()
                
                Form {
                    Section("名称") {
                        TextField("活动名称（1..10 字）", text: $name)
                            .onChange(of: name) { _, new in
                                if new.count > 10 { name = String(new.prefix(10)) }
                            }
                    }

                    Section("时间") {
                        Stepper("开始：\(AppConfig.hourLabel(atMinute: start))", value: $start, in: 0...(AppConfig.totalMinutes - AppConfig.minDuration), step: AppConfig.snapMinutes)
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("时长：\(durationInt) 分钟")
                                    .font(.headline)
                                Spacer()
                            }
                            Slider(
                                value: $durationValue,
                                in: Double(AppConfig.minDuration)...Double(AppConfig.maxDuration),
                                step: Double(AppConfig.durationStep)
                            )
                        }
                        .padding(.top, 4)
                    }

                    Section("颜色") {
                        colorGrid
                    }

                    Section {
                        Button("保存更改", action: save)
                            .buttonStyle(.borderedProminent)

                        Button("保存为预设", action: saveAsPreset)
                            .buttonStyle(.bordered)

                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Text("删除活动")
                        }
                    }
                }
            }
            .navigationTitle("编辑活动")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
            .alert(isPresented: Binding(get: { errorMsg != nil }, set: { if !$0 { errorMsg = nil } })) {
                Alert(title: Text(errorMsg ?? ""))
            }
            .confirmationDialog("确认删除该活动？", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                Button("删除", role: .destructive, action: deleteAct)
            }
        }
        .onAppear {
            print("调试：CardEditorSheet onAppear - \(act.name)")
        }
    }

    private var colorGrid: some View {
        let colors = Array(ColorPalette.whiteList).sorted()
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
            ForEach(colors, id: \.self) { hex in
                Button {
                    colorHex = hex
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(hex: hex) ?? .gray)
                            .frame(width: 28, height: 28)
                        if colorHex.uppercased() == hex.uppercased() {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.white)
                                .shadow(radius: 1)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("颜色 \(hex)")
            }
        }
        .padding(.vertical, 6)
    }

    private func save() {
        print("调试：保存按钮被点击")
        let snappedStart = AppConfig.snap(start)
        let snappedDuration = durationInt
        let color = ColorPalette.normalizedHex(colorHex)

        switch store.updateActivity(act, newName: name, newStart: snappedStart, newDuration: snappedDuration, newColorHex: color) {
        case .success:
            HapticsService.success()
            dismiss()
        case .failure(let err):
            HapticsService.warning()
            errorMsg = (err as NSError).userInfo[NSLocalizedDescriptionKey] as? String ?? err.localizedDescription
        }
    }

    private func deleteAct() {
        print("调试：删除按钮被点击")
        store.deleteActivity(act)
        dismiss()
    }

    private func saveAsPreset() {
        print("调试：保存为预设按钮被点击")
        let now = Date()
        let nameLimited = String(name.prefix(10))
        let dur = durationInt
        let color = ColorPalette.normalizedHex(colorHex)

        guard ActivityPreset.validate(name: nameLimited, duration: dur, colorHex: color) else {
            HapticsService.warning()
            errorMsg = "字段无效，无法保存为预设"
            return
        }
        // sortIndex 放末尾
        let nextIndex = (store.presets.map { $0.sortIndex }.max() ?? -1) + 1
        let preset = ActivityPreset(
            name: nameLimited,
            defaultDurationMin: dur,
            colorHex: color,
            sortIndex: nextIndex,
            createdAt: now,
            updatedAt: now
        )
        context.insert(preset)
        do {
            try context.save()
            store.loadPresets()
            HapticsService.success()
        } catch {
            HapticsService.warning()
            errorMsg = "保存预设失败：\(error.localizedDescription)"
        }
    }
}