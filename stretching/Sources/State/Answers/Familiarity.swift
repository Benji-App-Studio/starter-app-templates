import Foundation

/// Onboarding step 5. With flexibility, sets the starting level.
enum Familiarity: String, ChatChoice, Codable, Sendable {
    case never, recently, onAndOff, sixMonths, overYear

    var title: String {
        switch self {
        case .never: "I have never stretched"
        case .recently: "I started recently"
        case .onAndOff: "I stretch on and off"
        case .sixMonths: "Regularly for 6+ months"
        case .overYear: "Regularly for over a year"
        }
    }
}
