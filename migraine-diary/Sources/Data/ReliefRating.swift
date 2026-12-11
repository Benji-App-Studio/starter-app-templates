import Foundation

/// How the person felt something they tried went. Their own judgement, not a measurement.
enum ReliefRating: Int, Codable, CaseIterable, Identifiable, Sendable {
    case notRated = 0
    case didntHelp = 1
    case somewhat = 2
    case helped = 3

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .notRated: "Not rated"
        case .didntHelp: "Didn't help"
        case .somewhat: "Somewhat"
        case .helped: "Helped"
        }
    }

    var symbol: String {
        switch self {
        case .notRated: "circle.dashed"
        case .didntHelp: "hand.thumbsdown"
        case .somewhat: "hand.raised"
        case .helped: "hand.thumbsup"
        }
    }

    static let choices: [ReliefRating] = [.didntHelp, .somewhat, .helped]
}
