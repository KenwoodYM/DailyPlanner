import SwiftUI

// 设备方向管理器
class DeviceOrientationManager: ObservableObject {
    static let shared = DeviceOrientationManager()
    
    @Published var isSmallScreenDevice: Bool = false
    @Published var shouldForceLandscape: Bool = false
    
    private var isPortraitValue: Bool = false
    
    private init() {
        checkDeviceSize()
        setupOrientationListener()
        updateOrientationStatus()
    }
    
    // 检查设备尺寸
    private func checkDeviceSize() {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        let screenDiagonal = sqrt(pow(screenWidth, 2) + pow(screenHeight, 2))
        
        // 以4.7英寸(对角线约1194点)为分界线
        // iPhone SE (2nd generation) 对角线约为1194点
        isSmallScreenDevice = screenDiagonal <= 1200
        shouldForceLandscape = isSmallScreenDevice
    }
    
    // 设置方向监听器
    private func setupOrientationListener() {
        UIDevice.current.beginGeneratingDeviceOrientationNotifications()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(orientationChanged),
            name: UIDevice.orientationDidChangeNotification,
            object: nil
        )
    }
    
    @objc private func orientationChanged() {
        updateOrientationStatus()
    }
    
    private func updateOrientationStatus() {
        let orientation = UIDevice.current.orientation
        if orientation.isValidInterfaceOrientation {
            isPortraitValue = orientation.isPortrait
        } else {
            // 如果方向无效，使用屏幕尺寸判断
            isPortraitValue = UIScreen.main.bounds.height > UIScreen.main.bounds.width
        }
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    // 检查当前是否为竖屏
    var isPortrait: Bool {
        return isPortraitValue
    }
    
    // 检查当前是否为横屏
    var isLandscape: Bool {
        return !isPortraitValue
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        UIDevice.current.endGeneratingDeviceOrientationNotifications()
    }
}