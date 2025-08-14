import SwiftUI

struct AboutView: View {
    @Environment(\.presentationMode) var presentationMode
    
    let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "未知"
    let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "未知"
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 应用图标和名称
                    HStack {
                        Image(systemName: "calendar")
                            .font(.largeTitle)
                            .foregroundColor(.blue)
                        VStack(alignment: .leading) {
                            Text("亲子时间规划师")
                                .font(.title)
                                .fontWeight(.bold)
                            Text("拒绝打骂吼，改善亲子关系")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.bottom, 10)
                    
                    // 版本信息
                    SectionHeader(title: "版本信息")
                    VStack(alignment: .leading, spacing: 5) {
                        Text("版本: \(appVersion)")
                        Text("构建: \(buildNumber)")
                    }
                    .padding(.leading, 10)
                    
                    // 应用描述
                    SectionHeader(title: "应用描述")
                    Text("亲子时间规划师是一款专为家庭设计的时间管理应用，帮助家长合理规划和安排亲子活动时间，提升家庭时光的质量和效率。")
                        .padding(.leading, 10)
                    
                    // 开发者信息
                    SectionHeader(title: "开发者信息")
                    VStack(alignment: .leading, spacing: 5) {
                        Text("开发者: [广州市元镁计算机科技有限公司]")
                       
                        Text("支持邮箱:dailyplanner@you-may.cn")
                    }
                    .padding(.leading, 10)
                    
                    // 法律信息
                    SectionHeader(title: "法律信息")
                    VStack(spacing: 10) {
                        NavigationLink(destination: PrivacyPolicyView()) {
                            Label("隐私政策", systemImage: "lock.shield")
                        }
                        
                        NavigationLink(destination: EULAView()) {
                            Label("最终用户许可协议", systemImage: "doc.text")
                        }
                        
                        Link("许可协议", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                            .foregroundColor(.blue)
                    }
                    .padding(.leading, 10)
                    
                    // 版权信息
                    HStack {
                        Spacer()
                        Text("© 2025 [ 广州市元镁计算机科技有限公司]. 保留所有权利.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        Spacer()
                    }
                    .padding(.top, 20)
                }
                .padding()
            }
            .navigationTitle("关于")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("完成") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

struct SectionHeader: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.headline)
            .fontWeight(.semibold)
            .padding(.top, 10)
    }
}

struct AboutView_Previews: PreviewProvider {
    static var previews: some View {
        AboutView()
    }
}
