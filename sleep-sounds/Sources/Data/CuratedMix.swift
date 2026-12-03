import Foundation

/// A ready-made mix on Home and Sounds, with painted cover art from the asset catalog.
struct CuratedMix: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let cover: String
    let sounds: [MixSound]
    let timerMinutes: Int?

    /// True when every sound in the mix plays without a subscription.
    var isFree: Bool {
        sounds.allSatisfy { SoundLibrary.sound($0.id).isFree }
    }
}
