import SwiftUI
import UIKit

// 强制横屏修饰符
struct ForceLandscapeModifier: ViewModifier {
    @StateObject private var orientationManager = DeviceOrientationManager.shared
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                if orientationManager.isSmallScreenDevice {
                    // 强制横屏
                    UIDevice.current.setValue(UIInterfaceOrientation.landscapeLeft.rawValue, forKey: "orientation")
                    UIViewController.attemptRotationToDeviceOrientation()
                }
            }
            .onChange(of: orientationManager.isSmallScreenDevice) { isSmall in
                if isSmall {
                    // 强制横屏
                    UIDevice.current.setValue(UIInterfaceOrientation.landscapeLeft.rawValue, forKey: "orientation")
                    UIViewController.attemptRotationToDeviceOrientation()
                }
            }
    }
}

// 扩展 View 添加 forceLandscape 修饰符
extension View {
    func forceLandscape() -> some View {
        self.modifier(ForceLandscapeModifier())
    }
}