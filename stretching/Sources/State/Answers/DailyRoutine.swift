import Foundation

/// Office days bring desk breaks to Home.
enum DailyRoutine: String, AnswerChoice, Codable, Sendable {
    case office, home, moving

    var title: String {
        switch self {
        case .office: "I work at a desk"
        case .home: "I spend most of the day at home"
        case .moving: "I move most of the day"
        }
    }

    /// The pose Noa takes when you choose this.
    var art: String {
        switch self {
        case .office: "noa-neck-stretch"
        case .home: "noa-figure-four"
        case .moving: "noa-half-split"
        }
    }

    /// What she says to it.
    var reply: String {
        switch self {
        case .office: "I will put some desk breaks on Home."
        case .home: "Good. The floor is never far away."
        case .moving: "Then stretching is your time to rest."
        }
    }
}
