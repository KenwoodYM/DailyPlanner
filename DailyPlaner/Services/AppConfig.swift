import SwiftUI

enum AppConfig {
    static let dayStartHour = 17
    static let dayEndHour = 24
    static let totalMinutes = 420
    static let pointsPerMinute: CGFloat = 2
    static let timelineHeight: CGFloat = 840
    static let snapMinutes = 5
    static let minDuration = 5
    static let maxDuration = 270
    static let durationStep = 5
    static let autoScrollEdgeInset: CGFloat = 60
    static let autoScrollMinSpeed: CGFloat = 120 // pt/s
    static let autoScrollMaxSpeed: CGFloat = 240 // pt/s
    static let defaultColumnGap: CGFloat = 6
    static let minColumnGap: CGFloat = 4
}

// 时间换算与吸附
extension AppConfig {
    static func minutes(fromY y: CGFloat) -> Int {
        let m = Int(round(y / pointsPerMinute))
        return m
    }

    static func y(fromMinutes m: Int) -> CGFloat {
        CGFloat(m) * pointsPerMinute
    }

    static func snap(_ minutes: Int, step: Int = AppConfig.snapMinutes) -> Int {
        guard step > 0 else { return minutes }
        let snapped = Int(round(Double(minutes) / Double(step))) * step
        return max(0, min(totalMinutes, snapped))
    }

    static func isWithinBounds(start: Int, duration: Int) -> Bool {
        guard duration >= minDuration, duration <= maxDuration else { return false }
        guard start >= 0, start < totalMinutes else { return false }
        return (start + duration) <= totalMinutes
    }
}

// 侧栏宽度与时间标签工具
extension AppConfig {
    static func cardSidebarWidth(for totalWidth: CGFloat, totalHeight: CGFloat) -> CGFloat {
        if UIDevice.current.userInterfaceIdiom == .pad {
            let isLandscape = totalWidth > totalHeight
            return isLandscape ? 280 : 230
        } else {
            return 240 // iPhone 横屏
        }
    }

    static func hourLabel(atMinute mFromStart: Int) -> String {
        let total = dayStartHour * 60 + mFromStart
        let hour = (total / 60) % 24
        let minute = total % 60
        return String(format: "%02d:%02d", hour, minute)
    }
}