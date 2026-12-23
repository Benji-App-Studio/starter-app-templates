/// Why someone breathes with the app. Picked in onboarding and in Profile.
enum Goal: String, CaseIterable, Identifiable, Sendable {
    case sleep, stress, mood, energy, health

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sleep: "Better sleep"
        case .stress: "Less stress or anxiety"
        case .mood: "A brighter mood"
        case .energy: "Energy and focus"
        case .health: "Overall health"
        }
    }

    /// Shorter label for chips.
    var chip: String {
        switch self {
        case .sleep: "Sleep"
        case .stress: "Ease stress"
        case .mood: "Lift mood"
        case .energy: "Energy"
        case .health: "Health"
        }
    }

    var symbol: String {
        switch self {
        case .sleep: "moon.zzz"
        case .stress: "wind"
        case .mood: "sun.max"
        case .energy: "bolt"
        case .health: "heart"
        }
    }

    /// The glass icon in the asset catalog, used on the dusk screens.
    var icon: String {
        switch self {
        case .sleep: "icon-moon"
        case .stress: "icon-wind"
        case .mood: "icon-sun"
        case .energy: "icon-bolt"
        case .health: "icon-heart"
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
