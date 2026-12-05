import Foundation

enum ReminderType: String, CaseIterable, Identifiable {
    case feed, nap, pump, custom

    var id: String { rawValue }

    var title: String {
        switch self {
        case .feed: "Feed"
        case .nap: "Nap"
        case .pump: "Pump"
        case .custom: "Custom"
        }
    }

    var explanation: String {
        switch self {
        case .feed: "Based on the start time of the previous feeding session."
        case .nap: "Fixed times or wake windows, between your baby's daytime hours."
        case .pump: "Based on the start time of the previous pumping session."
        case .custom: "Anything else, at the times you pick, every day."
        }
    }

    var icon: String {
        switch self {
        case .feed: "icon-bottle"
        case .nap: "icon-sleep"
        case .pump: "icon-pump"
        case .custom: "icon-reminder"
        }
    }
}
