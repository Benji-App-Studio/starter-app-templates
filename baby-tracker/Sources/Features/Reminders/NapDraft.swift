import Foundation

/// The nap reminder being edited: daytime hours, naps per day, and fixed times or wake windows.
struct NapDraft {
    var wake = 420
    var bed = 1140
    var count = 3
    var usesWindows = false
    var fixed: [Date] = []
    var windows: [Int] = NapPlan.defaultWindows(count: 3)

    init() {
        fixed = NapPlan.defaultTimes(wake: wake, bed: bed, count: count).map(Self.date)
    }

    init(wake: Int, bed: Int) {
        self.wake = wake
        self.bed = bed
        fixed = NapPlan.defaultTimes(wake: wake, bed: bed, count: count).map(Self.date)
    }

    init(reminder: Reminder) {
        wake = reminder.wakeMinutes
        bed = reminder.bedMinutes
        count = reminder.napsPerDay
        usesWindows = reminder.usesWakeWindows
        let times = reminder.times.isEmpty ? NapPlan.defaultTimes(wake: wake, bed: bed, count: count) : reminder.times
        fixed = times.map(Self.date)
        windows = reminder.wakeWindows.isEmpty ? NapPlan.defaultWindows(count: count) : reminder.wakeWindows
    }

    var wakeDate: Date {
        get { Self.date(wake) }
        set { wake = Self.minutes(newValue) }
    }

    var bedDate: Date {
        get { Self.date(bed) }
        set { bed = Self.minutes(newValue) }
    }

    /// Keeps the fixed times and windows lists the same length as the nap count.
    mutating func resize() {
        let defaults = NapPlan.defaultTimes(wake: wake, bed: bed, count: count)
        while fixed.count < count { fixed.append(Self.date(defaults[fixed.count])) }
        fixed = Array(fixed.prefix(count))
        let windowDefaults = NapPlan.defaultWindows(count: 5)
        while windows.count < count { windows.append(windowDefaults[windows.count]) }
        windows = Array(windows.prefix(count))
    }

    func apply(to reminder: Reminder) {
        reminder.wakeMinutes = wake
        reminder.bedMinutes = bed
        reminder.napsPerDay = count
        reminder.usesWakeWindows = usesWindows
        reminder.times = fixed.map(Self.minutes)
        reminder.wakeWindows = windows
    }

    static func date(_ minutes: Int) -> Date {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
    }

    static func minutes(_ date: Date) -> Int {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }
}
