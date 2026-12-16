/// The "how do you feel right now?" check-in from onboarding.
enum Feeling: Int, CaseIterable, Identifiable {
    case tense = 1, restless, okay, calm, great

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .tense: "Tense"
        case .restless: "Restless"
        case .okay: "Okay"
        case .calm: "Calm"
        case .great: "Great"
        }
    }

    /// The glass icon in the asset catalog, used on the check-in rows.
    var icon: String {
        switch self {
        case .tense: "icon-bolt"
        case .restless: "icon-wind"
        case .okay: "icon-afternoon"
        case .calm: "icon-leaf"
        case .great: "icon-sun"
        }
    }

    var symbol: String {
        switch self {
        case .tense: "bolt.horizontal"
        case .restless: "tornado"
        case .okay: "cloud"
        case .calm: "leaf"
        case .great: "sun.max"
        }
    }
}
