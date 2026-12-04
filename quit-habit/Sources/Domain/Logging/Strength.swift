import Foundation

/// Craving strength on a 1–5 scale.
enum Strength {
    static let range = 1...5
    static let start = 3

    static func title(_ value: Int) -> String {
        switch value {
        case 1: "Very light"
        case 2: "Light"
        case 3: "Medium"
        case 4: "Strong"
        default: "Very strong"
        }
    }
}
