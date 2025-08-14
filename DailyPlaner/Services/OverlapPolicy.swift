import Foundation
import CoreGraphics

// 半开区间 [start, end)
public struct EventSeg: Identifiable, Equatable {
    public let id: UUID
    public var start: Int   // 分钟（相对 16:30）
    public var end: Int     // 分钟（相对 16:30），end = start + duration

    public init(id: UUID = UUID(), start: Int, end: Int) {
        self.id = id
        self.start = start
        self.end = end
    }

    public var duration: Int { max(0, end - start) }

    public func overlaps(with other: EventSeg) -> Bool {
        // 半开区间重叠判定
        return self.start < other.end && other.start < self.end
    }
}

public enum DenyReason: Error, Equatable {
    case exceedConcurrency
    case multipleClusters
    case clusterTooLarge
    case existingConflictWhileAddingToConflict

    public var message: String {
        switch self {
        case .exceedConcurrency:
            return "无法放置：同一时间最多允许 2 个活动"
        case .multipleClusters, .existingConflictWhileAddingToConflict:
            return "无法放置：请先解决已有重叠，再创建新的重叠"
        case .clusterTooLarge:
            return "无法放置：单次重叠仅允许 2 个活动"
        }
    }
}

enum OverlapPolicy {
    // O(n log n) 扫描线
    static func maxConcurrency(_ segs: [EventSeg]) -> Int {
        var points: [(t: Int, d: Int)] = []
        points.reserveCapacity(segs.count * 2)
        for e in segs {
            points.append((e.start, +1))
            points.append((e.end, -1))
        }
        points.sort { (a, b) -> Bool in
            if a.t != b.t { return a.t < b.t }
            // delta 升序，-1 在 +1 前
            return a.d < b.d
        }
        var cur = 0
        var ans = 0
        for p in points {
            cur += p.d
            ans = max(ans, cur)
        }
        return ans
    }

    // 链式重叠分簇（输入无需预排序）
    static func clusters(_ segs: [EventSeg]) -> [[EventSeg]] {
        if segs.isEmpty { return [] }
        let sorted = segs.sorted { (a, b) -> Bool in
            if a.start != b.start { return a.start < b.start }
            return a.end < b.end
        }
        var result: [[EventSeg]] = []
        var cur: [EventSeg] = []
        var curMaxEnd = -1

        for e in sorted {
            if cur.isEmpty || e.start < curMaxEnd {
                cur.append(e)
                curMaxEnd = max(curMaxEnd, e.end)
            } else {
                result.append(cur)
                cur = [e]
                curMaxEnd = e.end
            }
        }
        if !cur.isEmpty { result.append(cur) }
        return result
    }

    // hadConflictBefore：放置/编辑前当日是否已存在冲突
    static func validate(before: [EventSeg], candidate: EventSeg, hadConflictBefore: Bool) -> Result<Void, DenyReason> {
        var after = before
        after.append(candidate)

        // 5.2 并发上限
        if maxConcurrency(after) > 2 {
            return .failure(.exceedConcurrency)
        }

        // 5.3 冲突簇列表（并发>1）
        let clus = clusters(after).filter { maxConcurrency($0) > 1 }
        if clus.count > 1 {
            return .failure(.multipleClusters)
        }
        if let first = clus.first, first.count > 2 {
            return .failure(.clusterTooLarge)
        }

        // 5.4 当日已有冲突时，禁止新增任何重叠
        if hadConflictBefore {
            for e in before where e.overlaps(with: candidate) {
                return .failure(.existingConflictWhileAddingToConflict)
            }
        }

        return .success(())
    }

    static func hadConflict(_ segs: [EventSeg]) -> Bool {
        return maxConcurrency(segs) > 1
    }
}

// 建议的自由函数签名适配
@inline(__always)
func maxConcurrency(_ segs: [EventSeg]) -> Int {
    OverlapPolicy.maxConcurrency(segs)
}

@inline(__always)
func clusters(_ segs: [EventSeg]) -> [[EventSeg]] {
    OverlapPolicy.clusters(segs)
}

@inline(__always)
func validate(before: [EventSeg], candidate: EventSeg, hadConflictBefore: Bool) -> Result<Void, DenyReason> {
    OverlapPolicy.validate(before: before, candidate: candidate, hadConflictBefore: hadConflictBefore)
}