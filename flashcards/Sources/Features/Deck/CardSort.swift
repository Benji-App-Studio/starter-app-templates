import Foundation

enum CardSort: String, CaseIterable, Identifiable {
    case nextReview, newest, oldest, az, za

    var id: String { rawValue }

    var title: String {
        switch self {
        case .nextReview: "Next review"
        case .newest: "Newest first"
        case .oldest: "Oldest first"
        case .az: "A to Z"
        case .za: "Z to A"
        }
    }

    func sorted(_ cards: [Card]) -> [Card] {
        switch self {
        case .nextReview: cards.sorted { ($0.due ?? .distantPast, $0.createdAt) < ($1.due ?? .distantPast, $1.createdAt) }
        case .newest: cards.sorted { $0.createdAt > $1.createdAt }
        case .oldest: cards.sorted { $0.createdAt < $1.createdAt }
        case .az: cards.sorted { $0.front.localizedStandardCompare($1.front) == .orderedAscending }
        case .za: cards.sorted { $0.front.localizedStandardCompare($1.front) == .orderedDescending }
        }
    }
}
