import Foundation

/// The routine's starter tasks and the popular picks. Every pick opens a real screen or is a
/// simple check-off; none promise something the app cannot do.
enum RoutineConfig {
    static let picks: [PopularPick] = [
        PopularPick(category: "Mindfulness", title: "Mindful Breathing", action: .breathing, symbol: "wind"),
        PopularPick(category: "Journaling", title: "Track Your Mood", action: .mood, symbol: "face.smiling"),
        PopularPick(category: "Journaling", title: "Practice Gratitude", action: .gratitude, symbol: "heart.fill"),
        PopularPick(category: "Journaling", title: "Calm Your Anxiety", action: .anxiety, symbol: "cloud.sun.fill"),
        PopularPick(category: "Journaling", title: "Let Go of Stress", action: .worry, symbol: "leaf.fill"),
        PopularPick(category: "Self-Discovery", title: "Take a Test", action: .test, symbol: "square.grid.2x2.fill"),
        PopularPick(category: "Restoring", title: "Drink a Glass of Water", action: .check, symbol: "drop.fill"),
        PopularPick(category: "Restoring", title: "Stretch for Two Minutes", action: .check, symbol: "figure.cooldown"),
        PopularPick(category: "Restoring", title: "Step Outside", action: .check, symbol: "sun.max.fill"),
    ]
    /// Created on the first launch after onboarding, so Home never starts empty.
    static let starters: [PopularPick] = [picks[1], picks[0], picks[6]]
    static let customCategory = "My Task"
    static let customSymbol = "pencil"
    static let maxTimesPerDay = 10
}
