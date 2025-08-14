import Foundation

enum DateHelper {
    // 当地时区的"纯日期"（去时分秒）
    static func startOfLocalDay(_ date: Date) -> Date {
        var cal = Calendar.current
        cal.timeZone = TimeZone.current
        let comps = cal.dateComponents([.year, .month, .day], from: date)
        return cal.date(from: comps) ?? date
    }

    static func todayLocal() -> Date {
        startOfLocalDay(Date())
    }

    static func addDays(_ date: Date, days: Int) -> Date {
        var cal = Calendar.current
        cal.timeZone = TimeZone.current
        return startOfLocalDay(cal.date(byAdding: .day, value: days, to: date) ?? date)
    }

    static func isSameLocalDay(_ a: Date, _ b: Date) -> Bool {
        startOfLocalDay(a) == startOfLocalDay(b)
    }

    // yyyy-MM-dd 文本格式
    static func formatYYYYMMDD(_ date: Date) -> String {
        let df = Self.yyyyMMddFormatter
        return df.string(from: startOfLocalDay(date))
    }

    static func parseYYYYMMDD(_ str: String) -> Date? {
        let df = Self.yyyyMMddFormatter
        guard let d = df.date(from: str) else { return nil }
        return startOfLocalDay(d)
    }

    // 获取当天 16:30 的时间
    static func startOfPlanningPeriod(_ date: Date) -> Date {
        var cal = Calendar.current
        cal.timeZone = TimeZone.current
        var comps = cal.dateComponents([.year, .month, .day], from: date)
        comps.hour = AppConfig.dayStartHour
        comps.minute = AppConfig.dayStartMinute
        comps.second = 0
        return cal.date(from: comps) ?? date
    }

    private static var yyyyMMddFormatter: DateFormatter = {
        let df = DateFormatter()
        df.calendar = Calendar(identifier: .gregorian)
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = TimeZone.current
        df.dateFormat = "yyyy-MM-dd"
        return df
    }()
}