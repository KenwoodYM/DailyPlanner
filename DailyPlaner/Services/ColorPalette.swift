import SwiftUI
import UIKit

struct ColorPalette {
    // 固定 12 色白名单（十六进制）
    static let whiteList: Set<String> = [
        "#FFB6C1", // 樱花粉
        "#FFDAB9", // 蜜桃橙
        "#FFF68F", // 向日黄
        "#98FB98", // 薄荷绿
        "#87CEEB", // 天空蓝
        "#E6E6FA", // 薰衣草紫
        "#B0E0E6", // 海盐蓝
        "#90EE90", // 抹茶绿
        "#FF7F50", // 珊瑚粉
        "#F0E68C", // 蜂蜜黄
        "#F5F5F5", // 云朵灰
        "#191970"  // 夜空蓝
    ]
    
    // 为了兼容性，提供 allowedColors 别名
    static let allowedColors: [String] = Array(whiteList)

    static func isValid(hex: String) -> Bool {
        whiteList.contains(hex.uppercased())
    }

    static func normalizedHex(_ hex: String) -> String {
        var h = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if !h.hasPrefix("#") { h = "#" + h }
        return h
    }

    static func color(from hex: String) -> Color? {
        guard let ui = uiColor(from: hex) else { return nil }
        return Color(uiColor: ui)
    }

    static func uiColor(from hex: String) -> UIColor? {
        let h = normalizedHex(hex)
        guard h.count == 7 else { return nil }
        let rStr = String(h.dropFirst().prefix(2))
        let gStr = String(h.dropFirst(3).prefix(2))
        let bStr = String(h.dropFirst(5).prefix(2))
        var r: UInt64 = 0, g: UInt64 = 0, b: UInt64 = 0
        guard Scanner(string: rStr).scanHexInt64(&r),
              Scanner(string: gStr).scanHexInt64(&g),
              Scanner(string: bStr).scanHexInt64(&b)
        else { return nil }
        return UIColor(
            red: CGFloat(r) / 255.0,
            green: CGFloat(g) / 255.0,
            blue: CGFloat(b) / 255.0,
            alpha: 1.0
        )
    }
}

// 便捷扩展：Color(hex: "#RRGGBB")，仅当在白名单内时返回
extension Color {
    init?(hex: String) {
        let norm = ColorPalette.normalizedHex(hex)
        guard ColorPalette.isValid(hex: norm), let c = ColorPalette.color(from: norm) else {
            return nil
        }
        self = c
    }
}