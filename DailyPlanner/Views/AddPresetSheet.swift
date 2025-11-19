import SwiftUI
import CoreData

struct AddPresetSheet: View {
    @ObservedObject var store: TimePlannerStore
    @Binding var isPresented: Bool
    @Environment(\.managedObjectContext) private var context
    @ObservedObject private var localization = EmbeddedLocalizationService.shared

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
                Section("basic_info".embeddedLocalized) {
                    TextField("activity_name_hint".embeddedLocalized, text: $name)
                        .onChange(of: name) { newValue in
                            if newValue.count > 10 { name = String(newValue.prefix(10)) }
                        }
                    
                    HStack {
                        Text("duration".embeddedLocalized)
                        Spacer()
                        Text("\(durationInt) " + "minutes".embeddedLocalized)
                            .foregroundColor(.secondary)
                        Slider(
                            value: $durationValue,
                            in: Double(AppConfig.minDuration)...Double(AppConfig.maxDuration),
                            step: Double(AppConfig.durationStep)
                        ) {
                            Text("duration".embeddedLocalized)
                        }
                    }
                    
                    
                }

                Section("color".embeddedLocalized) {
                    colorGrid
                }
            }
            .navigationTitle("create_preset".embeddedLocalized)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("cancel".embeddedLocalized) {
                    isPresented = false
                },
                trailing: Button("save".embeddedLocalized) {
                    save()
                }
                .disabled(!canSave)
            )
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
                .accessibilityLabel("color".embeddedLocalized + " " + hex)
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
            errorMsg = "error_field_invalid".embeddedLocalized
            return
        }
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
            isPresented = false
        } catch {
            HapticsService.warning()
            errorMsg = "error_save_preset_failed".embeddedLocalized + ": " + error.localizedDescription
        }
    }
}
