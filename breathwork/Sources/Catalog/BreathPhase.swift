/// One timed part of a breath cycle.
struct BreathPhase: Hashable, Sendable {
    let kind: PhaseKind
    let seconds: Double
    /// How far the bellows is open at the end of this phase, 0 (closed) to 1 (wide).
    /// Nil keeps the inhale/exhale default: in fills to 1, out empties to 0, holds stay put.
    var reach: Double?
    /// Replaces the phase label, e.g. "Top up" for the second sip of a sigh.
    var label: String?

    static func inhale(_ s: Double, reach: Double? = nil, label: String? = nil) -> BreathPhase {
        BreathPhase(kind: .inhale, seconds: s, reach: reach, label: label)
    }
    static func hold(_ s: Double) -> BreathPhase { BreathPhase(kind: .hold, seconds: s) }
    static func exhale(_ s: Double) -> BreathPhase { BreathPhase(kind: .exhale, seconds: s) }
    static func rest(_ s: Double) -> BreathPhase { BreathPhase(kind: .rest, seconds: s) }

    var title: String { label ?? kind.label }
}
