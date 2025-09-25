import SwiftUI

struct HelpView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject private var localization = EmbeddedLocalizationService.shared
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HeaderView(title: localization.localized("help_guide_title"))
                    
                    // 核心功能介绍
                    ContentSection(title: localization.localized("help_core_features")) {
                        VStack(alignment: .leading, spacing: 15) {
                            FeatureView(
                                title: localization.localized("help_timeline_view"),
                                description: localization.localized("help_timeline_view_desc"),
                                icon: "calendar"
                            )
                            
                            FeatureView(
                                title: localization.localized("help_activity_cards"),
                                description: localization.localized("help_activity_cards_desc"),
                                icon: "square.on.square"
                            )
                            
                            FeatureView(
                                title: localization.localized("help_preset_templates"),
                                description: localization.localized("help_preset_templates_desc"),
                                icon: "doc.on.clipboard"
                            )
                            
                            FeatureView(
                                title: localization.localized("help_smart_conflict"),
                                description: localization.localized("help_smart_conflict_desc"),
                                icon: "exclamationmark.triangle"
                            )
                        }
                    }
                    
                    // 操作指南
                    ContentSection(title: localization.localized("help_operation_guide")) {
                        VStack(alignment: .leading, spacing: 15) {
                            InstructionView(
                                step: 1,
                                title: localization.localized("help_step_create"),
                                description: localization.localized("help_step_create_desc"),
                                imageName: nil // 这里可以添加实际的截图
                            )
                            
                            InstructionView(
                                step: 2,
                                title: localization.localized("help_step_edit"),
                                description: localization.localized("help_step_edit_desc"),
                                imageName: nil
                            )
                            
                            InstructionView(
                                step: 3,
                                title: localization.localized("help_step_move"),
                                description: localization.localized("help_step_move_desc"),
                                imageName: nil
                            )
                            
                            InstructionView(
                                step: 4,
                                title: localization.localized("help_step_complete"),
                                description: localization.localized("help_step_complete_desc"),
                                imageName: nil
                            )
                            
                            InstructionView(
                                step: 5,
                                title: localization.localized("help_step_delete"),
                                description: localization.localized("help_step_delete_desc"),
                                imageName: nil
                            )
                        }
                    }
                    
                    // 预设管理
                    ContentSection(title: localization.localized("help_preset_management")) {
                        VStack(alignment: .leading, spacing: 15) {
                            InstructionView(
                                step: 1,
                                title: localization.localized("help_step_add_preset"),
                                description: localization.localized("help_step_add_preset_desc"),
                                imageName: nil
                            )
                            
                            InstructionView(
                                step: 2,
                                title: localization.localized("help_step_edit_preset"),
                                description: localization.localized("help_step_edit_preset_desc"),
                                imageName: nil
                            )
                            
                            InstructionView(
                                step: 3,
                                title: localization.localized("help_step_delete_preset"),
                                description: localization.localized("help_step_delete_preset_desc"),
                                imageName: nil
                            )
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(localization.localized("help_guide_title"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button(localization.localized("done")) {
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
                    .font(.headline)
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
