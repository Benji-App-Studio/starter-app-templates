import Foundation
import UserNotifications

/// One local notification before it is handed to the system.
struct PlannedNotice {
    enum Moment {
        case once(Date)
        /// Every day at this many minutes after midnight.
        case daily(Int)
    }

    let id: String
    let title: String
    let body: String
    let moment: Moment

    /// The order in which notices get one of the 64 places the system keeps: daily ones first, then the soonest.
    var rank: Date {
        switch moment {
        case .once(let date): date
        case .daily: .distantPast
        }
    }

    var isPast: Bool {
        if case .once(let date) = moment { return date <= .now }
        return false
    }

    var request: UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let trigger = switch moment {
        case .once(let date):
            UNCalendarNotificationTrigger(dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date), repeats: false)
        case .daily(let minutes):
            UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: minutes / 60, minute: minutes % 60), repeats: true)
        }
        return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
    }
}
