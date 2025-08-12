import SwiftUI

struct PresetEditorSheet: View {
    let preset: ActivityPreset
    @ObservedObject var store: TimePlannerStore
    @Binding var isPresented: Bool
    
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
                Section("基本信息") {
                    TextField("预设名称", text: $name)
                        .onChange(of: name) { _, newValue in
                            // 限制长度为10个字符
                            if newValue.count > 10 {
                                name = String(newValue.prefix(10))
                            }
                        }
                    
                    HStack {
                        Text("时长")
                        Spacer()
                        Text("\(durationMin) 分钟")
                            .foregroundStyle(.secondary)
                    }
                    
                    Slider(
                        value: Binding(
                            get: { Double(durationMin) },
                            set: { durationMin = Int($0) }
                        ),
                        in: Double(minDuration)...Double(maxDuration),
                        step: Double(step)
                    ) {
                        Text("时长")
                    }
                }
                
                Section("颜色") {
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
            .navigationTitle("编辑预设")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        isPresented = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        savePreset()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onAppear {
            // 初始化表单数据
            name = preset.name
            selectedColorHex = preset.colorHex
            durationMin = preset.defaultDurationMin ?? 30
        }
        .alert(isPresented: Binding(get: { errorMsg != nil }, set: { if !$0 { errorMsg = nil } })) {
            Alert(title: Text("错误"), message: Text(errorMsg ?? ""), dismissButton: .default(Text("确定")))
        }
    }
    
    private func savePreset() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // 基本校验
        guard !trimmedName.isEmpty else {
            errorMsg = "预设名称不能为空"
            return
        }
        
        guard trimmedName.count <= 10 else {
            errorMsg = "预设名称不能超过10个字符"
            return
        }
        
        guard ColorPalette.allowedColors.contains(selectedColorHex) else {
            errorMsg = "请选择有效的颜色"
            return
        }
        
        guard durationMin >= minDuration && durationMin <= maxDuration else {
            errorMsg = "时长必须在 \(minDuration) 到 \(maxDuration) 分钟之间"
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