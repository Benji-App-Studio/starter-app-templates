import Foundation

/// Three slow poses, one after another.
struct Routine: Identifiable, Hashable, Sendable {
    struct Step: Hashable, Sendable {
        enum Show: Hashable, Sendable {
            case posy(PosyPose)
            /// The flower opens and closes with the breath.
            case breath
        }
        let name: String
        let cue: String
        let seconds: Int
        let show: Show
    }

    let id: String
    let title: String
    let text: String
    /// What you need.
    let note: String
    let steps: [Step]
    /// Free routines play without Pro.
    var isFree = false
    /// The days on which it helps most.
    let phases: [CycleBook.Phase]

    var minutes: Int { max(1, Int((Double(steps.map(\.seconds).reduce(0, +)) / 60).rounded())) }
    var cover: PosyPose { steps.lazy.compactMap { if case .posy(let pose) = $0.show { pose } else { nil } }.first ?? .welcome }
}
