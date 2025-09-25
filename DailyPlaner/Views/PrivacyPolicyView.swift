import SwiftUI

struct PrivacyPolicyView: View {
    @ObservedObject private var localization = EmbeddedLocalizationService.shared
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                HeaderView(title: localization.localized("privacy_title"))
                
                ContentSection(title: localization.localized("privacy_info_collection")) {
                    Text(localization.localized("privacy_info_collection_content"))
                }
                
                ContentSection(title: localization.localized("privacy_data_usage")) {
                    Text(localization.localized("privacy_data_usage_content"))
                }
                
                ContentSection(title: localization.localized("privacy_data_security")) {
                    Text(localization.localized("privacy_data_security_content"))
                }
                
                ContentSection(title: localization.localized("privacy_permissions")) {
                    Text(localization.localized("privacy_permissions_content"))
                }
                
                ContentSection(title: localization.localized("privacy_contact")) {
                    Text(localization.localized("privacy_contact_content"))
                }
            }
            .padding()
        }
        .navigationTitle(localization.localized("privacy_title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct PrivacyPolicyView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            PrivacyPolicyView()
        }
    }
}