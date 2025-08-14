import SwiftUI

struct HelpView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HeaderView(title: "使用指南")
                    
                    // 核心功能介绍
                    ContentSection(title: "核心功能") {
                        VStack(alignment: .leading, spacing: 15) {
                            FeatureView(
                                title: "时间轴视图",
                                description: "应用专注于下班后的时间规划（16:30-24:00），提供直观的时间轴视图来规划活动。",
                                icon: "calendar"
                            )
                            
                            FeatureView(
                                title: "活动卡片",
                                description: "通过拖拽预设模板到时间轴创建活动卡片，可以轻松管理各种亲子活动。",
                                icon: "square.on.square"
                            )
                            
                            FeatureView(
                                title: "预设模板",
                                description: "应用内置常用亲子活动模板，也可以创建自定义模板来提高规划效率。",
                                icon: "doc.on.clipboard"
                            )
                            
                            FeatureView(
                                title: "智能冲突检测",
                                description: "系统会自动检测时间冲突，确保合理安排亲子活动时间。",
                                icon: "exclamationmark.triangle"
                            )
                        }
                    }
                    
                    // 操作指南
                    ContentSection(title: "操作指南") {
                        VStack(alignment: .leading, spacing: 15) {
                            InstructionView(
                                step: 1,
                                title: "创建活动",
                                description: "从左侧预设卡片区域拖拽模板到时间轴来创建活动。",
                                imageName: nil // 这里可以添加实际的截图
                            )
                            
                            InstructionView(
                                step: 2,
                                title: "编辑活动",
                                description: "点击时间轴上的活动卡片可以编辑活动详情，包括名称、时间、颜色等。",
                                imageName: nil
                            )
                            
                            InstructionView(
                                step: 3,
                                title: "移动活动",
                                description: "长按活动卡片可以拖拽移动到其他时间段。",
                                imageName: nil
                            )
                            
                            InstructionView(
                                step: 4,
                                title: "完成活动",
                                description: "点击活动卡片右上角的圆圈图标可以标记活动为已完成。",
                                imageName: nil
                            )
                            
                            InstructionView(
                                step: 5,
                                title: "删除活动",
                                description: "进入编辑模式后，点击活动卡片左上角的删除按钮可以删除活动。",
                                imageName: nil
                            )
                        }
                    }
                    
                    // 预设管理
                    ContentSection(title: "预设管理") {
                        VStack(alignment: .leading, spacing: 15) {
                            InstructionView(
                                step: 1,
                                title: "添加预设",
                                description: "点击预设卡片区域右上角的加号按钮可以添加新的预设模板。",
                                imageName: nil
                            )
                            
                            InstructionView(
                                step: 2,
                                title: "编辑预设",
                                description: "进入编辑模式后，点击预设卡片左上角的编辑按钮可以修改预设。",
                                imageName: nil
                            )
                            
                            InstructionView(
                                step: 3,
                                title: "删除预设",
                                description: "进入编辑模式后，点击预设卡片左上角的删除按钮可以删除预设。",
                                imageName: nil
                            )
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("使用指南")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("完成") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

struct FeatureView: View {
    let title: String
    let description: String
    let icon: String
    
    var body: some View {
        HStack(alignment: .top) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .font(.title2)
                .frame(width: 30, alignment: .leading)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct InstructionView: View {
    let step: Int
    let title: String
    let description: String
    let imageName: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("\(step).")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 24, height: 24)
                    .background(Color.blue)
                    .clipShape(Circle())
                
                Text(title)
                    .font(.headline)
            }
            
            Text(description)
                .font(.body)
                .foregroundColor(.secondary)
                .padding(.leading, 32)
            
            // 这里可以添加截图展示
            if let imageName = imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 200)
                    .cornerRadius(8)
                    .padding(.leading, 32)
            }
        }
    }
}

struct HelpView_Previews: PreviewProvider {
    static var previews: some View {
        HelpView()
    }
}
