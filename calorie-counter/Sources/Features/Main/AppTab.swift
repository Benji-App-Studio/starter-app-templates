enum AppTab: Int, CaseIterable, Identifiable {
    case today, coach, me

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .today: "Today"
        case .coach: "Coach"
        case .me: "Me"
        }
    }

    var symbol: String {
        switch self {
        case .today: "circle.circle"
        case .coach: "book"
        case .me: "person"
        }
    }
}
