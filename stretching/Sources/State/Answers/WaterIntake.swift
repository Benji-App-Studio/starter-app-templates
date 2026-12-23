import Foundation

/// Onboarding step 12. Shown in Profile with a daily water tip on Home.
enum WaterIntake: String, ChatChoice, Codable, Sendable {
    case underTwo, twoFour, fiveSeven, overSeven

    var title: String {
        switch self {
        case .underTwo: "Less than 2 glasses"
        case .twoFour: "2-4 glasses"
        case .fiveSeven: "5-7 glasses"
        case .overSeven: "More than 7 glasses"
        }
    }
}

extension WaterIntake {
    /// A one-line tip on Home, tied to the answer.
    var tip: String {
        switch self {
        case .underTwo, .twoFour: "Muscles stretch more easily when you are hydrated. Try a glass of water before class."
        case .fiveSeven, .overSeven: "Nice work on water. Keep a glass nearby for after class."
        }
    }
}
