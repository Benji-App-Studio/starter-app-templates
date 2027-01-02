/// The answer to "How do you feel right now?" in the first run. It picks the breath you try next.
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

    var exerciseID: String {
        switch self {
        case .tense: "double-sigh"
        case .restless: "calm-down"
        case .okay: "even-flow"
        case .calm: "slow-tide"
        case .great: "rise-and-shine"
        }
    }

    var exercise: Exercise { Catalog.exercise(exerciseID) ?? Catalog.exercises[0] }
}
