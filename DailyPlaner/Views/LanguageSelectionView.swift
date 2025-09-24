import SwiftUI

struct LanguageSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("selectedLanguage") private var selectedLanguage: String = "zh-Hans"
    
    var body: some View {
        NavigationView {
            List {
                ForEach(LocalizationService.SupportedLanguage.allCases, id: \.rawValue) { language in
                    LanguageRow(
                        language: language,
                        isSelected: selectedLanguage == language.rawValue
                    ) {
                        selectedLanguage = language.rawValue
                        
                        // 设置应用语言
                        UserDefaults.standard.set([language.rawValue], forKey: "AppleLanguages")
                        UserDefaults.standard.synchronize()
                        
                        // 显示重启提示或重新加载应用
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle("language".localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("done".localized) {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct LanguageRow: View {
    let language: LocalizationService.SupportedLanguage
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(language.nativeDisplayName)
                        .font(.body)
                        .foregroundColor(.primary)
                    
                    if language.displayName != language.nativeDisplayName {
                        Text(language.displayName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(.accentColor)
                        .font(.body.weight(.semibold))
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .contentShape(Rectangle())
    }
}

#if DEBUG
struct LanguageSelectionView_Previews: PreviewProvider {
    static var previews: some View {
        LanguageSelectionView()
    }
}
#endif