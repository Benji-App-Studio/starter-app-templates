enum MainGoal: String, CaseIterable, Identifiable {
    case trackSteps, loseWeight, walkMore, trainRun, health, other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .trackSteps: "Track my steps"
        case .loseWeight: "Lose weight"
        case .walkMore: "Walk more"
        case .trainRun: "Train for a run"
        case .health: "Improve overall health"
        case .other: "Something else"
        }
    }

    var symbol: String {
        switch self {
        case .trackSteps: "shoeprints.fill"
        case .loseWeight: "scalemass"
        case .walkMore: "figure.walk"
        case .trainRun: "figure.run"
        case .health: "heart"
        case .other: "sparkles"
        }
    }

    /// The daily goal Stridely suggests for this goal, before the recent average is taken into account.
    var suggestedSteps: Int {
        switch self {
        case .trackSteps, .other: 7_000
        case .loseWeight: 10_000
        case .walkMore: 8_000
        case .trainRun: 12_000
        case .health: 9_000
        }
    }
}
