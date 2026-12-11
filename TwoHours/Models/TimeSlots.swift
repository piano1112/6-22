import Foundation

enum TimeSlots {
    /// 블록 시작 시간: 6, 8, 10, 12, 14, 16, 18, 20 (마지막 블록은 20–22)
    static let startHours: [Int] = Array(stride(from: 6, through: 20, by: 2))

    static func label(for startHour: Int) -> String {
        String(format: "%02d–%02d", startHour, startHour + 2)
    }

    /// 지금 시간이 속한 블록의 시작 시간. 6시 전이나 22시 이후면 nil.
    static func currentStartHour(at date: Date, calendar: Calendar = .current) -> Int? {
        let hour = calendar.component(.hour, from: date)
        guard hour >= 6, hour < 22 else { return nil }
        return hour - (hour % 2)
    }

    /// 그 날의 블록이 이미 끝났는지. 지난 날은 전부 끝났고, 앞으로의 날은 하나도 안 끝났어요.
    static func isPast(startHour: Int, on day: Date, now: Date, calendar: Calendar = .current) -> Bool {
        let today = calendar.startOfDay(for: now)
        let target = calendar.startOfDay(for: day)
        if target < today { return true }
        if target > today { return false }
        return calendar.component(.hour, from: now) >= startHour + 2
    }
}

enum DayKey {
    static func make(from date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}
