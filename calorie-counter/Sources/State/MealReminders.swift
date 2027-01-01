import Foundation

/// The three mealtimes and which of them Berry reminds of. Minutes after midnight, saved as one value.
struct MealReminders: Codable, Equatable {
    struct Slot: Codable, Equatable {
        var isOn: Bool
        var minutes: Int
    }

    var breakfast = Slot(isOn: false, minutes: 8 * 60)
    var lunch = Slot(isOn: false, minutes: 12 * 60 + 30)
    var dinner = Slot(isOn: false, minutes: 19 * 60)

    static let meals: [Meal] = [.breakfast, .lunch, .dinner]

    subscript(meal: Meal) -> Slot {
        get {
            switch meal {
            case .breakfast: breakfast
            case .lunch: lunch
            case .dinner, .snack: dinner
            }
        }
        set {
            switch meal {
            case .breakfast: breakfast = newValue
            case .lunch: lunch = newValue
            case .dinner: dinner = newValue
            case .snack: break
            }
        }
    }

    var isOn: Bool { Self.meals.contains { self[$0].isOn } }

    mutating func turnOff() {
        for meal in Self.meals { self[meal].isOn = false }
    }
}
