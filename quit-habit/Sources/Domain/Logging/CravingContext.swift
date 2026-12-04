import Foundation

/// "What is the context?" — one answer.
nonisolated enum CravingContext: String, Codable, CaseIterable, Identifiable, Sendable {
    case wakingUp, coffee, afterMeal, alcohol, party, friends, work, breakTime, driving, phone, home, boredom, conflict

    var id: String { rawValue }

    var title: String {
        switch self {
        case .wakingUp: "Waking up"
        case .coffee: "With a coffee"
        case .afterMeal: "After a meal"
        case .alcohol: "With a drink"
        case .party: "At a party"
        case .friends: "With friends who smoke"
        case .work: "At work"
        case .breakTime: "On a break"
        case .driving: "Driving"
        case .phone: "On the phone"
        case .home: "Relaxing at home"
        case .boredom: "Nothing to do"
        case .conflict: "After an argument"
        }
    }

    var symbol: String {
        switch self {
        case .wakingUp: "sunrise"
        case .coffee: "cup.and.saucer"
        case .afterMeal: "fork.knife"
        case .alcohol: "wineglass"
        case .party: "party.popper"
        case .friends: "person.2"
        case .work: "briefcase"
        case .breakTime: "pause.circle"
        case .driving: "car"
        case .phone: "phone"
        case .home: "sofa"
        case .boredom: "hourglass"
        case .conflict: "bolt.horizontal"
        }
    }
}
