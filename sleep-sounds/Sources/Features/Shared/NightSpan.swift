import Foundation

/// A night laid out on the clock: when the mix starts, when its fade begins and when the room is
/// silent. Drawn by `NightBand` and spoken by the readout, so the two always say the same times.
struct NightSpan: Equatable {
    let start: Date
    /// Minutes before silence, or nil to play until stopped.
    let timerMinutes: Int?
    /// The fade-out length from Settings.
    let fadeSeconds: Int

    /// When the room goes silent, or nil when the mix plays all night.
    var end: Date? {
        timerMinutes.map { start.addingTimeInterval(Double($0) * 60) }
    }

    /// The share of the band the fade takes, 0 when there is no timer.
    var fadeShare: Double {
        guard let timerMinutes, timerMinutes > 0 else { return 0 }
        let share = Double(fadeSeconds) / (Double(timerMinutes) * 60)
        return min(1, max(Theme.Proportion.fadeFloor, share))
    }

    /// "11:49 PM"
    static func clock(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }

    /// The trailing label under the band.
    var endText: String {
        end.map { "Silent by \(Self.clock($0))" } ?? "Until you stop it"
    }

    /// One sentence for VoiceOver: "From 11:04 PM. Fades out over 1 min, silent by 11:49 PM."
    func spoken(startWord: String) -> String {
        let opening = "\(startWord) \(Self.clock(start))."
        guard let end else { return "\(opening) Plays until you stop it." }
        return "\(opening) Fades out over \(NightFormat.fade(fadeSeconds)), silent by \(Self.clock(end))."
    }
}
