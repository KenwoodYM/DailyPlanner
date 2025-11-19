import SwiftUI

// 简单的横屏支持修饰符（iOS 15兼容）
struct LandscapeSupportModifier: ViewModifier {
    @StateObject private var orientationManager = DeviceOrientationManager.shared
    
    func body(content: Content) -> some View {
        content
            // 对于小屏幕设备，直接应用强制横屏修饰符
            .modifier(ForceLandscapeModifier())
    }
}

// 扩展 View 添加 landscapeSupport 修饰符
extension View {
    func landscapeSupport() -> some View {
        self.modifier(LandscapeSupportModifier())
    }
}