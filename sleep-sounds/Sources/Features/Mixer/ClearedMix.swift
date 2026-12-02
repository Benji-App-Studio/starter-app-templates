import Foundation

/// The mix just cleared from the mixer, kept until the next change so Undo can bring it back.
struct ClearedMix: Equatable {
    let sounds: [MixSound]
    let timerMinutes: Int?
}
