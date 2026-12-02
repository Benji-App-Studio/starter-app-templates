import Foundation

/// What set a craving off. Stored by id on the craving.
nonisolated struct CravingTrigger: Identifiable, Hashable {
    let id: String
    let label: String
    let symbol: String

    static let all: [CravingTrigger] = [
        CravingTrigger(id: "stress", label: "Stress", symbol: "cloud.bolt"),
        CravingTrigger(id: "social", label: "Being around it", symbol: "person.2"),
        CravingTrigger(id: "boredom", label: "Boredom", symbol: "hourglass"),
        CravingTrigger(id: "routine", label: "Habit moment", symbol: "arrow.triangle.2.circlepath"),
        CravingTrigger(id: "coffee", label: "Coffee or a meal", symbol: "cup.and.saucer"),
        CravingTrigger(id: "unsure", label: "Not sure", symbol: "questionmark.circle"),
    ]

    static func label(for id: String?) -> String? {
        all.first { $0.id == id }?.label
    }

    static func symbol(for id: String?) -> String? {
        all.first { $0.id == id }?.symbol
    }
}
