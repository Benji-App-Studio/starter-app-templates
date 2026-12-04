import Foundation

/// A fasting plan. The id is also its label ("16:8").
struct FastingProtocol: Identifiable, Hashable, Sendable {
    let id: String
    let level: FastingLevel
    let fastHours: Int
    let eatHours: Int
    /// One line a person would say about who this is for.
    let note: String

    /// Plans beyond the free set open the paywall when picked without a subscription.
    var isFree: Bool { level != .expert }

    /// The plans the picker offers, grouped by level. Edit this list to change them.
    static let all: [FastingProtocol] = [
        FastingProtocol(id: "12:12", level: .beginner, fastHours: 12, eatHours: 12, note: "Skip late snacks. A gentle first week."),
        FastingProtocol(id: "13:11", level: .beginner, fastHours: 13, eatHours: 11, note: "One more hour than 12:12."),
        FastingProtocol(id: "14:10", level: .beginner, fastHours: 14, eatHours: 10, note: "A later breakfast, nothing after dinner."),
        FastingProtocol(id: "16:8", level: .regular, fastHours: 16, eatHours: 8, note: "The most common plan. Lunch to dinner."),
        FastingProtocol(id: "17:7", level: .regular, fastHours: 17, eatHours: 7, note: "A slightly shorter window."),
        FastingProtocol(id: "18:6", level: .regular, fastHours: 18, eatHours: 6, note: "Two meals in six hours."),
        FastingProtocol(id: "20:4", level: .expert, fastHours: 20, eatHours: 4, note: "One big meal and a snack."),
        FastingProtocol(id: "21:3", level: .expert, fastHours: 21, eatHours: 3, note: "A three-hour window."),
        FastingProtocol(id: "22:2", level: .expert, fastHours: 22, eatHours: 2, note: "For experienced fasters."),
        FastingProtocol(id: "23:1", level: .expert, fastHours: 23, eatHours: 1, note: "One meal a day."),
    ]

    static let defaultID = "16:8"

    static func with(id: String) -> FastingProtocol {
        all.first { $0.id == id } ?? all[3]
    }

    static func isKnown(_ id: String) -> Bool {
        all.contains { $0.id == id }
    }
}
