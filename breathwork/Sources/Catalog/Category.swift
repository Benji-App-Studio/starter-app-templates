/// How an exercise is meant to make you feel. Each has its own Sume art.
enum Category: String, CaseIterable, Identifiable, Sendable {
    case calm, sleep, energize, focus, relief, balance

    var id: String { rawValue }

    var title: String {
        switch self {
        case .calm: "Calm"
        case .sleep: "Sleep"
        case .energize: "Energize"
        case .focus: "Focus"
        case .relief: "Relief"
        case .balance: "Balance"
        }
    }

    /// The glass icon in the asset catalog, used on the Home feeling tiles.
    var icon: String {
        switch self {
        case .calm: "icon-leaf"
        case .sleep: "icon-night"
        case .energize: "icon-bolt"
        case .focus: "icon-focus"
        case .relief: "icon-wind"
        case .balance: "icon-mountain"
        }
    }

    var symbol: String {
        switch self {
        case .calm: "water.waves"
        case .sleep: "moon.stars"
        case .energize: "sun.max"
        case .focus: "scope"
        case .relief: "wind"
        case .balance: "circle.lefthalf.filled"
        }
    }

    /// Asset catalog image name.
    var art: String { "art-\(rawValue)" }
}
