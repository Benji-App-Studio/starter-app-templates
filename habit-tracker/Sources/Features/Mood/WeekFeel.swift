import Foundation

/// How the last seven days felt, from the moods that were logged. A summary of what the person said,
/// not a measurement.
enum WeekFeel: Int, CaseIterable {
    case light, even, mixed, heavy

    var title: String {
        switch self {
        case .light: "A light week"
        case .even: "An even week"
        case .mixed: "A mixed week"
        case .heavy: "A heavy week"
        }
    }

    var message: String {
        switch self {
        case .light: "Most of your moods were bright."
        case .even: "More good moments than hard ones."
        case .mixed: "Good and hard moments side by side."
        case .heavy: "Many hard moments. Small goals are enough now."
        }
    }

    init?(_ moods: [MoodEntry], today: Day) {
        let recent = moods.filter { today - Day($0.date) < 7 }
        guard !recent.isEmpty else { return nil }
        let strain = recent.map(\.mood.strain).reduce(0, +) / Double(recent.count)
        self = switch strain {
        case ..<0.25: .light
        case ..<0.5: .even
        case ..<0.75: .mixed
        default: .heavy
        }
    }
}
