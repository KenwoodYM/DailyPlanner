import SwiftUI
import UIKit

// 强制横屏修饰符 - 使用现代 API，避免 UIDevice.orientation 警告
struct ForceLandscapeModifier: ViewModifier {
    @StateObject private var orientationManager = DeviceOrientationManager.shared
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                if orientationManager.isSmallScreenDevice {
                    requestLandscapeOrientation()
                }
            }
            .onChange(of: orientationManager.isSmallScreenDevice) { isSmall in
                if isSmall {
                    requestLandscapeOrientation()
                }
            }
    }
    
    private func requestLandscapeOrientation() {
        // 使用现代 API 请求横屏方向
        if #available(iOS 16.0, *) {
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
            let geometryPreferences = UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: .landscape)
            windowScene.requestGeometryUpdate(geometryPreferences) { error in
                #if DEBUG
                if let error = error as NSError? {
                    print("Orientation update failed: \(error.localizedDescription)")
                }
                #endif
            }
        } else {
            // iOS 15 fallback - 使用 Info.plist 中的方向限制即可
            // 不再调用废弃的 setValue:forKey: 方法
            UIViewController.attemptRotationToDeviceOrientation()
        }
    }
}

// 扩展 View 添加 forceLandscape 修饰符
extension View {
    func forceLandscape() -> some View {
        self.modifier(ForceLandscapeModifier())
    }
}