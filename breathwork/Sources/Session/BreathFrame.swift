/// Where a session is at one instant. Everything on the player screen is read from this,
/// so the orb, the label, the countdown, the sound and the haptics can never drift apart.
struct BreathFrame: Equatable {
    let segment: Int
    /// Cycles finished before this one, across all segments.
    let breaths: Int
    let phaseIndex: Int
    let phase: BreathPhase
    /// 0 to 1 through the current phase.
    let progress: Double
    /// Seconds left in the current phase, rounded up for display.
    let phaseRemaining: Int
    /// How full the orb is, 0 to 1, eased.
    let level: Double
    let finished: Bool

    /// Changes whenever a new phase starts.
    var phaseKey: Int { (breaths * 16 + phaseIndex) * 64 + segment }
}
