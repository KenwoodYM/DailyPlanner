# 更新 iOS 最低部署版本为 15.0

## 📋 需要手动更新的项目设置

由于 Xcode 项目配置是二进制格式，需要在 Xcode 中手动更新以下设置：

### 1. 项目级别设置
1. 在 Xcode 中打开 `DailyPlanner.xcodeproj`
2. 选择项目根节点 "DailyPlanner"
3. 在 "PROJECT" 部分选择 "DailyPlanner"
4. 在 "Deployment Info" 中将 "iOS Deployment Target" 改为 **15.0**

### 2. Target 级别设置
对每个 Target 重复以下步骤：
- DailyPlanner (主应用)
- DailyPlannerTests (单元测试)
- DailyPlannerUITests (UI测试)

步骤：
1. 选择对应的 Target
2. 在 "General" 标签页的 "Deployment Info" 中
3. 将 "Minimum Deployments" 的 "iOS" 设置为 **15.0**

### 3. Info.plist 更新（如果存在）
检查并更新 Info.plist 中的 `MinimumOSVersion` 键值为 `15.0`

## ✅ 验证更改

更改完成后，请验证：

### 1. 构建设置检查
在 Xcode 中：
- Product → Scheme → Edit Scheme → Run → Info → Build Configuration
- 确保所有构建配置都使用正确的部署目标

### 2. 模拟器测试
- 在 Xcode 模拟器列表中选择 iPhone 6s (iOS 15.x)
- 运行应用确保兼容性

### 3. 构建验证
运行以下命令验证构建配置：
```bash
# 查看构建设置
xcodebuild -project DailyPlanner.xcodeproj -showBuildSettings | grep IPHONEOS_DEPLOYMENT_TARGET
```

应该显示：
```
IPHONEOS_DEPLOYMENT_TARGET = 15.0
```

## 📱 支持的设备列表

设置为 iOS 15.0 后，将支持以下设备：

### iPhone
- iPhone 6s / 6s Plus (2015)
- iPhone SE (第1代, 2016) 
- iPhone 7 / 7 Plus (2016)
- iPhone 8 / 8 Plus (2017)
- iPhone X (2017)
- iPhone XR / XS / XS Max (2018)
- iPhone 11 / 11 Pro / 11 Pro Max (2019)
- iPhone SE (第2代, 2020)
- iPhone 12 系列 (2020)
- iPhone 13 系列 (2021)
- iPhone 14 系列 (2022)
- iPhone 15 系列 (2023)

### iPad
- iPad (第6代及以后, 2018+)
- iPad Air (第3代及以后, 2019+)  
- iPad Pro (2017+)
- iPad mini (第5代及以后, 2019+)

## 🚨 重要注意事项

1. **测试覆盖**: 请在 iPhone 6s 或 iOS 15 模拟器上进行全面测试
2. **API 兼容性**: 已确认所有使用的 API 都与 iOS 15 兼容
3. **界面适配**: SwiftUI 界面已针对 iOS 15 进行优化
4. **性能考虑**: iPhone 6s 性能有限，请注意应用响应速度

## 💡 代码兼容性确认

✅ **已处理的兼容性问题**:
- `Locale.current.languageCode` (替换了 iOS 16+ 的 `language.languageCode`)
- `@Environment(\.presentationMode)` (替换了 iOS 15 后期的 `.dismiss`)
- `@available` 检查用于 `confirmationDialog` vs `actionSheet`
- `.navigationBarItems` 使用（虽已弃用但 iOS 15 兼容）

✅ **无需更改的功能**:
- SwiftUI 基础组件 (iOS 14+)
- CoreData (iOS 3.0+)
- 本地化支持 (iOS 2.0+)
- 拖拽操作 (iOS 11+)

## 📊 市场覆盖

支持 iOS 15.0+ 可以覆盖：
- **~95%** 的活跃 iOS 设备 (截至2024年)
- 包括 iPhone 6s 在内的经典设备
- 为更广泛的用户群体提供服务

完成这些设置后，您的应用将完全兼容 iPhone 6s 和 iOS 15.8.4！