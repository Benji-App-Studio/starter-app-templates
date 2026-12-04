import Foundation

/// One of the "What have you been up to?" icons on a mood card.
struct Activity: Identifiable, Hashable {
    let id: String
    let title: String
    let symbol: String

    static func named(_ id: String) -> Activity? { MoodConfig.activities.first { $0.id == id } }
}
