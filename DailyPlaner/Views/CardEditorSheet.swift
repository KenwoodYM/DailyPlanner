import SwiftUI
import CoreData

struct CardEditorSheet: View {
    let act: ScheduledActivity
    @ObservedObject var store: TimePlannerStore
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.managedObjectContext) private var context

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
        _name = State(initialValue: act.name ?? "")
        _start = State(initialValue: Int(act.startMinFrom1700))
        _duration = State(initialValue: Int(act.durationMin))
        _durationValue = State(initialValue: Double(act.durationMin))
        _colorHex = State(initialValue: act.colorHex ?? "#FFB6C1")
    }

    var body: some View {
        NavigationView {
            VStack {
                
                Form {
                    Section("名称") {
                        TextField("活动名称（1..10 字）", text: $name)
                            .onChange(of: name) { new in
                                if new.count > 10 { name = String(new.prefix(10)) }
                            }
                    }

                    Section("时间") {
                        Stepper("开始：\(AppConfig.hourLabel(atMinute: start))", value: $start, in: 0...(AppConfig.totalMinutes - AppConfig.minDuration), step: AppConfig.snapMinutes)
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("时长：\(durationInt) 分钟")
                                    .font(.headline)
                                
                                Slider(
                                    value: $durationValue,
                                    in: Double(AppConfig.minDuration)...Double(AppConfig.maxDuration),
                                    step: Double(AppConfig.durationStep)
                                )
                            }
                            
                        }
                        .padding(.top, 4)
                    }

                    Section("颜色") {
                        colorGrid
                    }
                }
            }
            .navigationTitle("编辑活动")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: HStack {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    Button("保存预设") { saveAsPreset() }
                },
                trailing: Button("保存") { save() }
            )
            .alert(isPresented: Binding(get: { errorMsg != nil }, set: { if !$0 { errorMsg = nil } })) {
                Alert(title: Text(errorMsg ?? ""))
            }
            .actionSheet(isPresented: $showDeleteConfirm) {
                ActionSheet(
                    title: Text("确认删除该活动？"),
                    buttons: [
                        .destructive(Text("删除")) {
                            deleteAct()
                        },
                        .cancel()
                    ]
                )
            }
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
       
        let snappedStart = AppConfig.snap(start)
        let snappedDuration = durationInt
        let color = ColorPalette.normalizedHex(colorHex)

        switch store.updateActivity(act, newName: name, newStart: snappedStart, newDuration: snappedDuration, newColorHex: color) {
        case .success:
            HapticsService.success()
            presentationMode.wrappedValue.dismiss()
        case .failure(let err):
            HapticsService.warning()
            errorMsg = (err as NSError).userInfo[NSLocalizedDescriptionKey] as? String ?? err.localizedDescription
        }
    }

    private func deleteAct() {
        
        store.deleteActivity(act)
        presentationMode.wrappedValue.dismiss()
    }

    private func saveAsPreset() {
       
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
        let preset = ActivityPreset(context: context)
        preset.id = UUID()
        preset.name = nameLimited
        preset.defaultDurationMin = Int16(dur)
        preset.colorHex = color
        preset.sortIndex = Int16(nextIndex)
        preset.createdAt = now
        preset.updatedAt = now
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