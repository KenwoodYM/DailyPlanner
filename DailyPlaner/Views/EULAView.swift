import SwiftUI

struct EULAView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                HeaderView(title: "最终用户许可协议")
                
                ContentSection(title: "授权") {
                    Text("本应用通过 App Store 授权给您使用，受标准的 App Store 条款和本协议的约束。")
                }
                
                ContentSection(title: "使用限制") {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("您不得：")
                        Text("• 反向工程、反编译或尝试获取应用源代码")
                            .padding(.leading, 20)
                        Text("• 修改、改编或创建应用的衍生作品")
                            .padding(.leading, 20)
                        Text("• 出售、出租或以其他方式转让应用")
                            .padding(.leading, 20)
                    }
                }
                
                ContentSection(title: "免责声明") {
                    Text("应用按\"现状\"提供，不提供任何形式的保证。开发者不对因使用或无法使用应用而造成的任何损害负责。")
                }
                
                ContentSection(title: "知识产权") {
                    Text("应用的所有权利、所有权和利益均归开发者所有。")
                }
                
                ContentSection(title: "法律适用") {
                    Text("本协议受中国法律管辖。")
                }
            }
            .padding()
        }
        .navigationTitle("最终用户许可协议")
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