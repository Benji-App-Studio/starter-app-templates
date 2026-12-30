extension Metric {
    var art: Art {
        switch self {
        case .smokeFree: .nimbusProud
        case .money: .valueCoins
        case .units: .valueNosmoke
        case .time: .valueHourglass
        }
    }

    /// The goals this figure counts towards.
    var goals: GoalCategory {
        switch self {
        case .smokeFree: .progress
        case .money: .money
        case .units: .units
        case .time: .time
        }
    }
}
