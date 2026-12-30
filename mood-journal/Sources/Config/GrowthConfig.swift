import Foundation

/// The five stages of Pip's plant on Growth: the active days each one needs and its words.
/// `PlantStage` picks the stage; the pictures are `plant0`…`plant4` in the asset catalog.
enum GrowthConfig {
    static let stages: [(days: Int, title: String, line: String)] = [
        (0, "A seed in good soil", "One small check-in waters it."),
        (3, "A first sprout", "You keep coming back, and it shows."),
        (7, "A young plant", "A week of days that were for you."),
        (14, "Full of leaves", "Two weeks of care. Look at it grow."),
        (30, "In full bloom", "Thirty days. This one is all yours."),
    ]
    static let grew = "Your plant has grown"
    static let missedDay = "A missed day never takes a leaf away."
}
