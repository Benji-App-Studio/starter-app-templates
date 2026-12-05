nonisolated enum ChallengeRule: Hashable, Sendable {
    /// Reach this many steps on every day of the challenge.
    case everyDay(Int)
    /// Reach this many steps in total over the challenge.
    case total(Int)
}
