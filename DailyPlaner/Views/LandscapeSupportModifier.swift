import SwiftUI

// 简单的横屏支持修饰符（iOS 15兼容）
struct LandscapeSupportModifier: ViewModifier {
    @StateObject private var orientationManager = DeviceOrientationManager.shared
    
    func body(content: Content) -> some View {
        content
            // 在iOS 15中，我们不能直接强制横屏，但可以提供提示
            .overlay(
                Group {
                    if orientationManager.isSmallScreenDevice && orientationManager.isPortrait {
                        VStack {
                            Spacer()
                            VStack(spacing: 20) {
                                Image(systemName: "rotate.left")
                                    .font(.system(size: 50))
                                    .foregroundColor(.blue)
                                
                                Text("请将设备横屏使用")
                                    .font(.title2)
                                    .multilineTextAlignment(.center)
                                
                                Text("为了获得最佳体验，请将设备横屏使用")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(radius: 10)
                            .padding()
                            Spacer()
                        }
                        .background(Color.black.opacity(0.5))
                        .edgesIgnoringSafeArea(.all)
                    } else {
                        EmptyView()
                    }
                }
            )
    }
}

// 扩展 View 添加 landscapeSupport 修饰符
extension View {
    func landscapeSupport() -> some View {
        self.modifier(LandscapeSupportModifier())
    }
}