enum WorkoutKind: String, CaseIterable, Identifiable {
    case walk, indoorWalk, run, hike

    var id: String { rawValue }

    var title: String {
        switch self {
        case .walk: "Outdoor walk"
        case .indoorWalk: "Indoor walk"
        case .run: "Outdoor run"
        case .hike: "Hike"
        }
    }

    var symbol: String {
        switch self {
        case .walk: "figure.walk"
        case .indoorWalk: "figure.walk.treadmill"
        case .run: "figure.run"
        case .hike: "figure.hiking"
        }
    }

    /// Indoor workouts have no route; they count steps only.
    var tracksRoute: Bool { self != .indoorWalk }

    /// Rough kcal per kg per km, used when only distance is known.
    var energyFactor: Double {
        switch self {
        case .walk, .indoorWalk: 0.53
        case .run: 1.0
        case .hike: 0.75
        }
    }
}
