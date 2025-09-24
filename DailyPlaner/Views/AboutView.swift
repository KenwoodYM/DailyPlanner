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
                    SectionHeader(title: "about_version".localized)
                    VStack(alignment: .leading, spacing: 5) {
                        Text("about_version".localized + ": \(appVersion)")
                        Text("Build: \(buildNumber)")
                    }
                    .padding(.leading, 10)
                    
                    // App description
                    SectionHeader(title: "about_description".localized)
                    Text("about_description".localized)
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
                    SectionHeader(title: "about_developer".localized)
                    VStack(alignment: .leading, spacing: 5) {
                        Text("about_developer".localized + ": [GuangZhou YouMay Technology Co., Ltd.]")
                       
                        Text("about_contact".localized + ": dailyplanner@you-may.cn")
                    }
                    .padding(.leading, 10)
                    
                    // Legal info
                    SectionHeader(title: "Legal Information")
                    VStack(spacing: 10) {
                        NavigationLink(destination: PrivacyPolicyView()) {
                            Label("about_privacy".localized, systemImage: "lock.shield")
                        }
                        
                        NavigationLink(destination: EULAView()) {
                            Label("about_eula".localized, systemImage: "doc.text")
                        }
                        
                        Link("License Agreement", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                            .foregroundColor(.blue)
                    }
                    .padding(.leading, 10)
                    
                    // Copyright info
                    HStack {
                        Spacer()
                        Text("© 2025 [GuangZhou YouMay Technology Co., Ltd.]. All rights reserved.")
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
