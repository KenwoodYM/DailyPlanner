import SwiftUI
import SwiftData

struct AddPresetSheet: View {
    @ObservedObject var store: TimePlannerStore
    @Binding var isPresented: Bool
    @Environment(\.modelContext) private var context

    @State private var name: String = ""
    @State private var durationValue: Double = 30 // 拖动选择（步长 5）
    @State private var colorHex: String = Array(ColorPalette.whiteList).sorted().first ?? "#FFB6C1"
    @State private var errorMsg: String?

    private var durationInt: Int {
        let snapped = Int(round(durationValue / Double(AppConfig.durationStep))) * AppConfig.durationStep
        return max(AppConfig.minDuration, min(AppConfig.maxDuration, snapped))
    }

    var body: some View {
        NavigationView {
            Form {
                Section("基本信息") {
                    TextField("活动名称（1..10 字）", text: $name)
                        .onChange(of: name) { _, new in
                            if new.count > 10 { name = String(new.prefix(10)) }
                        }
                    
                    HStack {
                        Text("时长")
                        Spacer()
                        Text("\(durationInt) 分钟")
                            .foregroundStyle(.secondary)
                    }
                    
                    Slider(
                        value: $durationValue,
                        in: Double(AppConfig.minDuration)...Double(AppConfig.maxDuration),
                        step: Double(AppConfig.durationStep)
                    ) {
                        Text("时长")
                    }
                }

                Section("颜色") {
                    colorGrid
                }
            }
            .navigationTitle("添加预设")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        isPresented = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        save()
                    }
                    .disabled(!canSave)
                }
            }
            .alert(isPresented: Binding(get: { errorMsg != nil }, set: { if !$0 { errorMsg = nil } })) {
                Alert(title: Text(errorMsg ?? ""))
            }
        }
        .onAppear {
            // 设定默认颜色为白名单第一个
            colorHex = Array(ColorPalette.whiteList).sorted().first ?? colorHex
        }
    }

    private var canSave: Bool {
        ActivityPreset.validate(
            name: name,
            duration: durationInt,
            colorHex: colorHex
        )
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
        let now = Date()
        let nameLimited = String(name.prefix(10))
        let dur = durationInt
        let color = ColorPalette.normalizedHex(colorHex)

        guard ActivityPreset.validate(name: nameLimited, duration: dur, colorHex: color) else {
            HapticsService.warning()
            errorMsg = "字段无效，无法保存"
            return
        }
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
            isPresented = false
        } catch {
            HapticsService.warning()
            errorMsg = "保存预设失败：\(error.localizedDescription)"
        }
    }
}