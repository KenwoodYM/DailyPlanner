import SwiftUI

struct AboutView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject private var localizationService = EmbeddedLocalizationService.shared
    
    let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
    let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unknown"
    
    @State private var showLanguageSelection = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // App icon and name
                    HStack {
                        Image(systemName: "calendar")
                            .font(.largeTitle)
                            .foregroundColor(.blue)
                        VStack(alignment: .leading) {
                            Text(localizationService.localized("app_title"))
                                .font(.title)
                            Text(localizationService.localized("app_description"))
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.bottom, 10)
                    
                    // Version info
                    SectionHeader(title: localizationService.localized("about_version"))
                    VStack(alignment: .leading, spacing: 5) {
                        Text(localizationService.localized("about_version") + ": \(appVersion)")
                        Text(localizationService.localized("build") + ": \(buildNumber)")
                    }
                    .padding(.leading, 10)
                    
                    // App description
                    SectionHeader(title: localizationService.localized("about_description"))
                    Text(localizationService.localized("about_description"))
                        .padding(.leading, 10)
                    
                    // Settings section
                    SectionHeader(title: localizationService.localized("settings"))
                    VStack(spacing: 10) {
                        Button(action: { showLanguageSelection = true }) {
                            HStack {
                                Label(localizationService.localized("language"), systemImage: "globe")
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .foregroundColor(.primary)
                    }
                    .padding(.leading, 10)
                    
                    // Developer info
                    SectionHeader(title: localizationService.localized("about_developer"))
                    VStack(alignment: .leading, spacing: 5) {
                        Text(localizationService.localized("about_developer") + ": [GuangZhou YouMay Technology Co., Ltd.]")
                       
                        Text(localizationService.localized("about_contact") + ": dailyplanner@you-may.cn")
                    }
                    .padding(.leading, 10)
                    
                    // Legal info
                    SectionHeader(title: localizationService.localized("legal_information"))
                    VStack(spacing: 10) {
                        NavigationLink(destination: PrivacyPolicyView()) {
                            Label(localizationService.localized("about_privacy"), systemImage: "lock.shield")
                        }
                        
                        NavigationLink(destination: EULAView()) {
                            Label(localizationService.localized("about_eula"), systemImage: "doc.text")
                        }
                        
                        Link(localizationService.localized("license_agreement"), destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                            .foregroundColor(.blue)
                    }
                    .padding(.leading, 10)
                    
                    // Copyright info
                    HStack {
                        Spacer()
                        Text(localizationService.localized("copyright"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        Spacer()
                    }
                    .padding(.top, 20)
                }
                .padding()
            }
            .navigationTitle(localizationService.localized("about"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button(localizationService.localized("done")) {
                presentationMode.wrappedValue.dismiss()
            })
            .sheet(isPresented: $showLanguageSelection) {
                LanguageSelectionView()
            }
        }
    }
}

struct SectionHeader: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.headline)
            .font(.headline)
            .padding(.top, 10)
    }
}

struct AboutView_Previews: PreviewProvider {
    static var previews: some View {
        AboutView()
    }
}
