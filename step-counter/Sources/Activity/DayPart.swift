enum DayPart: Int, CaseIterable, Identifiable {
    case morning, afternoon, evening, night

    var id: Int { rawValue }

    init(hour: Int) {
        switch hour {
        case 6..<12: self = .morning
        case 12..<18: self = .afternoon
        case 18..<23: self = .evening
        default: self = .night
        }
    }

    var title: String {
        switch self {
        case .morning: "Morning"
        case .afternoon: "Afternoon"
        case .evening: "Evening"
        case .night: "Night"
        }
    }

    /// For a sentence: "in the evening", "at night".
    var phrase: String { self == .night ? "at night" : "in the \(title.lowercased())" }

    var symbol: String {
        switch self {
        case .morning: "sunrise"
        case .afternoon: "sun.max"
        case .evening: "sunset"
        case .night: "moon.stars"
        }
    }
}
