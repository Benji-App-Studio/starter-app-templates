import Foundation

enum Meal: String, CaseIterable, Identifiable {
    case breakfast, lunch, dinner, snack

    var id: String { rawValue }

    var label: String {
        switch self {
        case .breakfast: "Breakfast"
        case .lunch: "Lunch"
        case .dinner: "Dinner"
        case .snack: "Snacks"
        }
    }

    /// The share of the day suggested for this meal. People who told the quiz that they snack get a bigger
    /// snack and smaller meals; the four always add up to 1.
    func share(snacks: Bool) -> Double {
        switch self {
        case .breakfast: snacks ? 0.23 : 0.25
        case .lunch: snacks ? 0.33 : 0.35
        case .dinner: snacks ? 0.27 : 0.3
        case .snack: snacks ? 0.17 : 0.1
        }
    }

    /// The suggested calories for this meal, rounded to the nearest 10.
    func budget(of target: Int, snacks: Bool) -> Int {
        Int((Double(target) * share(snacks: snacks) / 10).rounded()) * 10
    }

    /// The meal a food eaten at this hour most likely belongs to.
    static func forTime(_ date: Date, calendar: Calendar = .current) -> Meal {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        let minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        return switch minutes {
        case ..<(4 * 60): .snack
        case ..<(11 * 60): .breakfast
        case ..<(15 * 60): .lunch
        case ..<(17 * 60 + 30): .snack
        case ..<(22 * 60): .dinner
        default: .snack
        }
    }

    /// The main meal that comes next at this hour. Snacks come last, when the others are logged.
    static func coming(at date: Date, calendar: Calendar = .current) -> Meal {
        let hour = calendar.component(.hour, from: date)
        return hour < 11 ? .breakfast : hour < 15 ? .lunch : .dinner
    }
}
