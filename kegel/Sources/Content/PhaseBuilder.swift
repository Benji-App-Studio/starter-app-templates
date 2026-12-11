import Foundation

/// Appends numbered phases for `Program`.
struct PhaseBuilder {
    private(set) var phases: [Phase] = []

    mutating func ready(_ cue: String) {
        append(kind: .ready, seconds: 3, setName: "Get ready", cue: cue)
    }

    mutating func rest(seconds: Int) {
        append(kind: .rest, seconds: seconds, setName: "Rest", cue: "Breathe and let everything go.")
    }

    mutating func reps(name: String, count: Int, squeeze: Int, relax: Int, cue: String) {
        for rep in 1...count {
            append(kind: .squeeze, seconds: squeeze, setName: name, cue: cue, rep: rep, of: count)
            append(kind: .relax, seconds: relax, setName: name, cue: "Let go completely.", rep: rep, of: count)
        }
    }

    mutating func breaths(name: String, count: Int, inhale: Int, exhale: Int, cue: String) {
        for rep in 1...count {
            append(kind: .inhale, seconds: inhale, setName: name, cue: cue, rep: rep, of: count)
            append(kind: .exhale, seconds: exhale, setName: name, cue: "Slow and long, lips soft.", rep: rep, of: count)
        }
    }

    mutating func work(name: String, seconds: Int, cue: String, symbol: String) {
        append(kind: .work, seconds: seconds, setName: name, cue: cue, symbol: symbol)
    }

    private mutating func append(kind: PhaseKind, seconds: Int, setName: String, cue: String,
                                 rep: Int? = nil, of total: Int? = nil, symbol: String? = nil) {
        phases.append(Phase(id: phases.count, kind: kind, seconds: seconds, setName: setName, cue: cue,
                            rep: rep, repsInSet: total, symbol: symbol))
    }
}
