import Foundation

/// Every reminder time between the first and the last, at the chosen interval.
struct ReminderSchedule: Hashable {
    let startHour: Int
    let endHour: Int
    let intervalMinutes: Int

    var slots: [DateComponents] {
        guard intervalMinutes > 0, endHour >= startHour else { return [] }
        return stride(from: startHour * 60, through: endHour * 60, by: intervalMinutes).map { minutes in
            DateComponents(hour: minutes / 60, minute: minutes % 60)
        }
    }

    /// "8 reminders a day".
    var countText: String {
        slots.count == 1 ? "1 reminder a day" : "\(slots.count) reminders a day"
    }

    /// "8:00 to 22:00", in the phone's own clock style.
    var windowText: String {
        "\(Self.hourText(startHour)) to \(Self.hourText(endHour))"
    }

    static func hourText(_ hour: Int) -> String {
        let date = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: .now) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }
}
