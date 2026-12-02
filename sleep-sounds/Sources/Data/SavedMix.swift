import Foundation
import SwiftData

/// A saved mix: the sounds with their levels and the sleep timer to start it with.
@Model
final class SavedMix {
    var name: String
    var soundsData: Data
    /// Minutes until the mix fades out, or nil to play until stopped.
    var timerMinutes: Int?
    var createdAt: Date

    init(name: String, sounds: [MixSound], timerMinutes: Int?, createdAt: Date = .now) {
        self.name = name
        self.soundsData = MixSound.encode(sounds)
        self.timerMinutes = timerMinutes
        self.createdAt = createdAt
    }

    var sounds: [MixSound] {
        MixSound.decode(soundsData)
    }

    /// True when this saved mix holds these sounds with this timer, whatever the levels.
    func holds(_ mix: [MixSound], timerMinutes minutes: Int?) -> Bool {
        timerMinutes == minutes && MixSound.sameSounds(sounds, mix)
    }
}
