import SwiftUI
import UIKit

struct ColorPalette {
    // 固定 18 色白名单（十六进制）- 温馨、活泼、讨小孩喜欢的颜色
    static let whiteList: Set<String> = [
        "#FFD1DC", // 樱花粉（浅粉）
        "#FFB6C1", // 泡泡糖粉
        "#FF9AA2", // 珊瑚粉
        "#FFC3A0", // 蜜桃橙
        "#FFD700", // 奶油黄
        "#FFFACD", // 香草黄
        "#E6E6FA", // 薰衣草紫
        "#D8BFD8", // 粉紫
        "#B5EAD7", // 薄荷绿
        "#C7F0BD", // 苹果绿
        "#ACE1AF", // 嫩草绿
        "#A2D2FF", // 天空蓝
        "#B0E0E6", // 粉蓝
        "#F5C3C2", // 玫瑰粉
        "#F8B195", // 西柚橙
        "#F7E1D3", // 奶油杏
        "#FFCCCB", // 浅珊瑚粉
        "#D4A5A5"  // 玫瑰棕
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