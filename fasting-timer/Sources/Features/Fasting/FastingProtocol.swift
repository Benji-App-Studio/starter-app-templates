import Foundation

/// A fasting plan. The id is also its label ("16:8").
struct FastingProtocol: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let fastHours: Int
    let eatHours: Int
    /// One line a person would say about who this is for.
    let note: String

    /// The plans the picker offers. Edit this list to change them; everything else reads from it.
    static let all: [FastingProtocol] = [
        FastingProtocol(id: "12:12", name: "Gentle", fastHours: 12, eatHours: 12, note: "Skip late snacks. A first week."),
        FastingProtocol(id: "14:10", name: "Easy", fastHours: 14, eatHours: 10, note: "A late breakfast, nothing after dinner."),
        FastingProtocol(id: "16:8", name: "Classic", fastHours: 16, eatHours: 8, note: "The most common plan. Lunch to dinner."),
        FastingProtocol(id: "18:6", name: "Focused", fastHours: 18, eatHours: 6, note: "A short eating window, two meals."),
        FastingProtocol(id: "20:4", name: "Intense", fastHours: 20, eatHours: 4, note: "One big meal and a snack."),
        FastingProtocol(id: "23:1", name: "One meal", fastHours: 23, eatHours: 1, note: "One meal a day. For experienced fasters."),
    ]

    static let defaultID = "16:8"

    /// The plan with this id, or 16:8 when the id is unknown.
    static func with(id: String) -> FastingProtocol {
        all.first { $0.id == id } ?? all[2]
    }

    static func isKnown(_ id: String) -> Bool {
        all.contains { $0.id == id }
    }
}
