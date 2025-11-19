import SwiftUI

struct EULAView: View {
    @ObservedObject private var localization = EmbeddedLocalizationService.shared
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                HeaderView(title: localization.localized("eula_title"))
                
                ContentSection(title: localization.localized("eula_authorization")) {
                    Text(localization.localized("eula_authorization_content"))
                }
                
                ContentSection(title: localization.localized("eula_restrictions")) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(localization.localized("eula_restrictions_intro"))
                        Text(localization.localized("eula_restriction_1"))
                            .padding(.leading, 20)
                        Text(localization.localized("eula_restriction_2"))
                            .padding(.leading, 20)
                        Text(localization.localized("eula_restriction_3"))
                            .padding(.leading, 20)
                    }
                }
                
                ContentSection(title: localization.localized("eula_disclaimer")) {
                    Text(localization.localized("eula_disclaimer_content"))
                }
                
                ContentSection(title: localization.localized("eula_intellectual_property")) {
                    Text(localization.localized("eula_intellectual_property_content"))
                }
                
                ContentSection(title: localization.localized("eula_governing_law")) {
                    Text(localization.localized("eula_governing_law_content"))
                }
            }
            .padding()
        }
        .navigationTitle(localization.localized("eula_title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EULAView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            EULAView()
        }
    }
}