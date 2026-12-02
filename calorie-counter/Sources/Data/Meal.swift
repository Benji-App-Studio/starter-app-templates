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

    /// The share of the day's calories suggested for this meal. The four add up to 1.
    var share: Double {
        switch self {
        case .breakfast: 0.25
        case .lunch: 0.35
        case .dinner: 0.3
        case .snack: 0.1
        }
    }

    /// The suggested calories for this meal, rounded to the nearest 10.
    func budget(of target: Int) -> Int {
        Int((Double(target) * share / 10).rounded()) * 10
    }

    /// The meal most people are logging at this hour.
    static func forTime(_ date: Date = .now) -> Meal {
        let hour = Calendar.current.component(.hour, from: date)
        if hour < 11 { return .breakfast }
        if hour < 15 { return .lunch }
        if hour < 21 { return .dinner }
        return .snack
    }
}
