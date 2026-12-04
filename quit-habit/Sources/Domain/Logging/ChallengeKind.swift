import Foundation

nonisolated enum ChallengeKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case budget, date

    var id: String { rawValue }

    var title: String {
        switch self {
        case .budget: "Budget"
        case .date: "Date"
        }
    }

    var detail: String {
        switch self {
        case .budget: "Save up for something with the money you no longer spend."
        case .date: "Reach a day that matters to you without smoking."
        }
    }

    var symbol: String {
        switch self {
        case .budget: "banknote"
        case .date: "calendar"
        }
    }
}
