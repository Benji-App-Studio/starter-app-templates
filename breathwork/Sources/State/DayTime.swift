/// When someone prefers to breathe. Picked in onboarding; sets the first reminder.
enum DayTime: String, CaseIterable, Identifiable {
    case morning, afternoon, evening

    var id: String { rawValue }

    var title: String {
        switch self {
        case .morning: "Morning"
        case .afternoon: "Afternoon"
        case .evening: "Evening"
        }
    }

    var symbol: String {
        switch self {
        case .morning: "sunrise"
        case .afternoon: "sun.max"
        case .evening: "moon"
        }
    }

    /// The glass icon in the asset catalog.
    var icon: String {
        switch self {
        case .morning: "icon-sunrise"
        case .afternoon: "icon-afternoon"
        case .evening: "icon-night"
        }
    }

    /// Hour and minute of the default reminder.
    var reminderTime: (hour: Int, minute: Int) {
        switch self {
        case .morning: (8, 0)
        case .afternoon: (13, 0)
        case .evening: (21, 30)
        }
    }
}
