import Foundation
import SwiftUI

enum LayoutHelper {
    // 返回某个活动在时间轴中的水平布局信息（两列或全宽）
    // 变更：将可用区域限定为 contentWidth 的 80%，并整体靠右对齐，避免遮挡左侧时间刻度。
    static func layoutInfo(for act: ScheduledActivity, in all: [ScheduledActivity], contentWidth: CGFloat) -> (width: CGFloat, xCenter: CGFloat) {
        let usable = max(0, contentWidth * 0.8)
        let rightStart = contentWidth - usable // 右侧区域的起点（左边界）
        
        let segs = all.map { $0.eventSeg }
        let conflictClusters = clusters(segs).filter { maxConcurrency($0) > 1 }

        // 无冲突或该活动不在冲突簇内：全宽（此处为右侧 80% 区域的全宽）
        guard let cluster = conflictClusters.first, cluster.contains(where: { $0.id == act.id }) else {
            let width = usable
            return (width, rightStart + width / 2.0)
        }

        // 两列分配（在右侧 80% 区域内）
        let gap = AppConfig.defaultColumnGap
        let colWidth = max(0, (usable - gap) / 2.0)

        // 将 cluster 中的 EventSeg 对应回 ScheduledActivity
        let clusterActs = all.filter { a in cluster.contains(where: { $0.id == a.id }) }
            .sorted { (a1: ScheduledActivity, a2: ScheduledActivity) in
                let start1 = Int(a1.startMinFrom1700)
                let start2 = Int(a2.startMinFrom1700)
                if start1 != start2 {
                    return start1 < start2
                }
                let end1 = start1 + Int(a1.durationMin)
                let end2 = start2 + Int(a2.durationMin)
                return end1 < end2
            }

        var leftEnd = -1
        var rightEnd = -1
        var indexMap: [UUID: Int] = [:] // 0 左, 1 右

        for a in clusterActs {
            let start = Int(a.startMinFrom1700)
            let end = Int(a.endMinFrom1700)
            if start >= leftEnd {
                indexMap[a.id ?? UUID()] = 0
                leftEnd = end
            } else {
                indexMap[a.id ?? UUID()] = 1
                rightEnd = max(rightEnd, end)
            }
        }

        let actId = act.id ?? UUID()
        let col = indexMap[actId] ?? 0
        let xCenter = rightStart + (colWidth / 2.0) + CGFloat(col) * (colWidth + gap)
        let width = colWidth
        return (width, xCenter)
    }
}

// 自由函数形式（与规格建议一致）
func layoutInfo(for act: ScheduledActivity, in all: [ScheduledActivity], contentWidth: CGFloat) -> (width: CGFloat, xCenter: CGFloat) {
    LayoutHelper.layoutInfo(for: act, in: all, contentWidth: contentWidth)
}