enum Sex: String, CaseIterable, Identifiable {
    case female, male, other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .female: "Female"
        case .male: "Male"
        case .other: "Prefer not to say"
        }
    }
}
