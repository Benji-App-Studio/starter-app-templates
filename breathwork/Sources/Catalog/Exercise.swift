/// A breathing pattern people can play for any length of time.
struct Exercise: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let category: Category
    let phases: [BreathPhase]
    let summary: String
    /// How to breathe, shown under the pattern.
    var how = "In through the nose, out through the mouth."

    /// Seconds for one full cycle.
    var cycle: Double { phases.reduce(0) { $0 + $1.seconds } }

    /// "in 4 · hold 4 · out 6".
    var patternText: String {
        phases.map { "\($0.label?.lowercased() ?? $0.kind.short) \(Formats.beat($0.seconds))" }
            .joined(separator: " · ")
    }

    /// Breaths per minute, rounded.
    var pace: Int { Int((60 / cycle).rounded()) }
}
