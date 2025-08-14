import SwiftUI

struct PrivacyPolicyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                HeaderView(title: "隐私政策")
                
                ContentSection(title: "信息收集") {
                    Text("亲子时间规划师不会收集、存储或传输任何个人身份信息。所有数据都安全地存储在用户的设备上。")
                }
                
                ContentSection(title: "数据使用") {
                    Text("应用使用的所有数据都仅用于提供核心功能，不会与任何第三方共享。")
                }
                
                ContentSection(title: "数据安全") {
                    Text("我们采取适当的安全措施保护用户数据，但由于数据存储在本地设备上，数据安全主要依赖于设备的安全性。")
                }
                
                ContentSection(title: "权限") {
                    Text("本应用不请求任何特殊权限。")
                }
                
                ContentSection(title: "联系我们") {
                    Text("如对本隐私政策有任何疑问，请通过 support@dailyplanner.com 与我们联系。")
                }
            }
            .padding()
        }
        .navigationTitle("隐私政策")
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