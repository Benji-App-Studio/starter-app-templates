import Foundation

extension Date {
    /// "Today at 7:00 PM", "Tomorrow at 8:30 AM" or "Friday, Dec 19 at 7:00 PM".
    var spokenDay: String {
        let calendar = Calendar.current
        let time = formatted(date: .omitted, time: .shortened)
        if calendar.isDateInToday(self) { return "Today at \(time)" }
        if calendar.isDateInTomorrow(self) { return "Tomorrow at \(time)" }
        return "\(formatted(.dateTime.weekday(.wide).month(.abbreviated).day())) at \(time)"
    }
}
