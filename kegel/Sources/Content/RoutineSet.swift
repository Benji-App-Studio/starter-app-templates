import Foundation

/// One block of a routine as the Before you start sheet and the player's strip show it: "Quick
/// flicks, 10 reps", "Rest, 10 s". Built from consecutive phases that share a set name.
struct RoutineSet: Identifiable, Sendable {
    let id: Int
    let name: String
    let kind: PhaseKind
    let reps: Int
    /// Seconds of effort per rep, or the whole length for rest and timed work.
    let effortSeconds: Int
    let totalSeconds: Int
    /// The first and last phase index the set covers.
    let range: ClosedRange<Int>

    /// "10 reps · 1 s hold", "45 s", "Rest 10 s".
    var detail: String {
        switch kind {
        case .rest: "\(totalSeconds) s"
        case .work: "\(totalSeconds) s"
        case .inhale, .exhale: "\(reps) breaths"
        default: "\(reps) reps · \(effortSeconds) s hold"
        }
    }

    static func sets(of phases: [Phase]) -> [RoutineSet] {
        var result: [RoutineSet] = []
        var start = 0
        for index in phases.indices {
            let isLast = index == phases.count - 1
            guard isLast || phases[index + 1].setName != phases[index].setName else { continue }
            let slice = phases[start...index]
            let first = slice.first!
            if first.kind != .ready {
                result.append(RoutineSet(id: result.count, name: first.setName, kind: first.kind,
                                         reps: slice.filter { $0.kind.countsAsRep }.count,
                                         effortSeconds: first.seconds,
                                         totalSeconds: slice.reduce(0) { $0 + $1.seconds },
                                         range: start...index))
            }
            start = index + 1
        }
        return result
    }
}
