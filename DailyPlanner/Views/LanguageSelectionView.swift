import SwiftUI

struct LanguageSelectionView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject private var localizationService = EmbeddedLocalizationService.shared
    
    var body: some View {
        NavigationView {
            List {
                ForEach(LocalizationService.SupportedLanguage.allCases, id: \.rawValue) { language in
                    LanguageRow(
                        language: language,
                        isSelected: localizationService.currentLanguage == language
                    ) {
                        // 使用内嵌本地化服务进行语言切换
                        localizationService.setLanguage(language)
                        
                        // 立即关闭页面，让用户看到语言切换效果
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .navigationTitle(localizationService.localized("language"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button(localizationService.localized("done")) {
                presentationMode.wrappedValue.dismiss()
            })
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