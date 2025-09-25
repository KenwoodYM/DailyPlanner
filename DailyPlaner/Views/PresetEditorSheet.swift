import SwiftUI

struct PresetEditorSheet: View {
    let preset: ActivityPreset
    @ObservedObject var store: TimePlannerStore
    @Binding var isPresented: Bool
    @ObservedObject private var localization = EmbeddedLocalizationService.shared
    
    @State private var name: String = ""
    @State private var selectedColorHex: String = ""
    @State private var durationMin: Int = 30
    @State private var errorMsg: String?
    
    private let minDuration = AppConfig.minDuration
    private let maxDuration = AppConfig.maxDuration
    private let step = AppConfig.durationStep
    
    var body: some View {
        NavigationView {
            Form {
                Section("basic_info".embeddedLocalized) {
                    TextField("preset_name_hint".embeddedLocalized, text: $name)
                        .onChange(of: name) { newValue in
                            // 限制长度为10个字符
                            if newValue.count > 10 {
                                name = String(newValue.prefix(10))
                            }
                        }
                    
                    HStack {
                        Text("duration".embeddedLocalized)
                        Spacer()
                        Text("\(durationMin) " + "minutes".embeddedLocalized)
                            .foregroundColor(.secondary)
                        Slider(
                            value: Binding(
                                get: { Double(durationMin) },
                                set: { durationMin = Int($0) }
                            ),
                            in: Double(minDuration)...Double(maxDuration),
                            step: Double(step)
                        ) {
                            Text("duration".embeddedLocalized)
                        }
                    }
                    
                    
                }
                
                Section("color".embeddedLocalized) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6), spacing: 10) {
                        ForEach(ColorPalette.allowedColors, id: \.self) { colorHex in
                            Button {
                                selectedColorHex = colorHex
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(Color(hex: colorHex) ?? .gray)
                                        .frame(width: 28, height: 28)
                                    if selectedColorHex.uppercased() == colorHex.uppercased() {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.white)
                                            .shadow(radius: 1)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
            .navigationTitle("edit_preset".embeddedLocalized)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("cancel".embeddedLocalized) {
                    isPresented = false
                },
                trailing: Button("save".embeddedLocalized) {
                    savePreset()
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            )
        }
        .onAppear {
            // 初始化表单数据
            name = preset.name ?? ""
            selectedColorHex = preset.colorHex ?? "#FFB6C1"
            durationMin = Int(preset.defaultDurationMin)
        }
        .alert(isPresented: Binding(get: { errorMsg != nil }, set: { if !$0 { errorMsg = nil } })) {
            Alert(title: Text("error".embeddedLocalized), message: Text(errorMsg ?? ""), dismissButton: .default(Text("ok".embeddedLocalized)))
        }
    }
    
    private func savePreset() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // 基本校验
        guard !trimmedName.isEmpty else {
            errorMsg = "error_preset_name_empty".embeddedLocalized
            return
        }
        
        guard trimmedName.count <= 10 else {
            errorMsg = "error_preset_name_too_long".embeddedLocalized
            return
        }
        
        guard ColorPalette.allowedColors.contains(selectedColorHex) else {
            errorMsg = "error_select_valid_color".embeddedLocalized
            return
        }
        
        guard durationMin >= minDuration && durationMin <= maxDuration else {
            errorMsg = String(format: "error_duration_range".embeddedLocalized, minDuration, maxDuration)
            return
        }
        
        // 更新预设
        let result = store.updatePreset(
            preset,
            newName: trimmedName,
            newDuration: durationMin,
            newColorHex: selectedColorHex
        )
        
        switch result {
        case .success:
            HapticsService.success()
            isPresented = false
        case .failure(let error):
            HapticsService.warning()
            errorMsg = (error as NSError).userInfo[NSLocalizedDescriptionKey] as? String ?? error.localizedDescription
        }
    }
}
