/// Profile's two sub-tabs.
enum ProfileSection: String, CaseIterable, Identifiable {
    case weight = "Weight"
    case nutrition = "Nutrition"

    var id: String { rawValue }
}
