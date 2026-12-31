/// What an exercise needs. The raw values are the equipment ids of the onboarding question; a gym also
/// has `machine` and `gym`, which nobody has to tick.
enum Gear: String, Sendable {
    case dumbbell, kettlebell, barbell, cable, bench, bands
    case ezBar = "ez-bar"
    case pullUpBar = "pull-up-bar"
    /// Leg press, leg curl, leg extension, pulldown.
    case machine
    /// Dip bars, an ab wheel.
    case gym

    /// True for the kit that puts a weight on the set.
    var isLoad: Bool {
        switch self {
        case .dumbbell, .kettlebell, .barbell, .cable, .bands, .ezBar, .machine: true
        case .bench, .pullUpBar, .gym: false
        }
    }
}
