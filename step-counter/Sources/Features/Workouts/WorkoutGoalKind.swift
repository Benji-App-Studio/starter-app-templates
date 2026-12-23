enum WorkoutGoalKind: String, CaseIterable, Identifiable {
    case open, steps, calories, minutes, distance

    var id: String { rawValue }

    var title: String {
        switch self {
        case .open: "Open"
        case .steps: "Steps"
        case .calories: "Calories"
        case .minutes: "Time"
        case .distance: "Distance"
        }
    }

    var symbol: String {
        switch self {
        case .open: "infinity"
        case .steps: "shoeprints.fill"
        case .calories: "flame"
        case .minutes: "clock"
        case .distance: "arrow.right"
        }
    }

    var defaultValue: Double {
        switch self {
        case .open: 0
        case .steps: 3_000
        case .calories: 300
        case .minutes: 30
        case .distance: 2
        }
    }

    var increment: Double {
        switch self {
        case .open: 0
        case .steps: 500
        case .calories: 25
        case .minutes: 5
        case .distance: 0.5
        }
    }

    var range: ClosedRange<Double> {
        switch self {
        case .open: 0...0
        case .steps: 500...50_000
        case .calories: 50...2_000
        case .minutes: 5...300
        case .distance: 0.5...50
        }
    }
}
