import Foundation

/// What someone wants more of. Chosen in the first run and changed on You; New Habit shows habits for
/// these first.
enum Goal: String, CaseIterable, Identifiable {
    case energy, calm, focus, movement, home

    var id: String { rawValue }

    var title: String {
        switch self {
        case .energy: "More energy"
        case .calm: "Calm and sleep"
        case .focus: "Focus and learning"
        case .movement: "Moving more"
        case .home: "A home in order"
        }
    }

    /// The picture on the press while this answer is chosen.
    var icon: String {
        switch self {
        case .energy: "habit-sun"
        case .calm: "habit-moon"
        case .focus: "habit-book"
        case .movement: "habit-shoe"
        case .home: "habit-plant"
        }
    }

    var ink: HabitColor {
        switch self {
        case .energy: .butter
        case .calm: .lavender
        case .focus: .sky
        case .movement: .coral
        case .home: .mint
        }
    }

    /// Habits to start with, best first. All of them can be built on the free plan.
    var presets: [HabitPreset] {
        let names = switch self {
        case .energy: ["Drink water", "Eat fruit", "Take vitamins", "Get some sun"]
        case .calm: ["Meditate", "Go to bed early", "Journal", "Stretch"]
        case .focus: ["Read", "Learn a language", "Deep work", "Draw"]
        case .movement: ["Walk", "Work out", "Run", "Yoga"]
        case .home: ["Tidy up", "Water the plants", "Cook at home", "Save money"]
        }
        return names.compactMap { name in HabitPresets.all.first { $0.name == name } }
    }

    /// The goals in the saved answers. People who came with an older version chose from other words.
    static func chosen(in answers: [String: String]) -> [Goal] {
        if let saved = answers[OnboardingStep.goal.rawValue] {
            return saved.split(separator: "|").compactMap { Goal(rawValue: String($0)) }
        }
        let older: [String: Goal] = [
            "Improve my health": .energy, "Feel better": .calm, "Reach my goals": .focus, "Become who I want to be": .home,
        ]
        return (answers["drive"] ?? "").split(separator: "|").compactMap { older[String($0)] }
    }

    /// As the answers store them.
    static func text(_ goals: Set<Goal>) -> String {
        allCases.filter(goals.contains).map(\.rawValue).joined(separator: "|")
    }
}
