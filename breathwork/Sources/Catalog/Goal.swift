/// Why someone breathes with the app. Picked in the first run and in Settings.
enum Goal: String, CaseIterable, Identifiable, Sendable {
    case sleep, stress, mood, energy, health

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sleep: "Better sleep"
        case .stress: "Less stress"
        case .mood: "A better mood"
        case .energy: "Energy and focus"
        case .health: "A calm moment each day"
        }
    }

    /// Shorter label for chips.
    var chip: String {
        switch self {
        case .sleep: "Sleep"
        case .stress: "Stress"
        case .mood: "Mood"
        case .energy: "Energy"
        case .health: "Calm moment"
        }
    }

    /// The categories recommended for this goal, best first.
    var categories: [Category] {
        switch self {
        case .sleep: [.sleep, .calm]
        case .stress: [.relief, .calm]
        case .mood: [.balance, .energize]
        case .energy: [.energize, .focus]
        case .health: [.balance, .calm]
        }
    }
}
