import Foundation

extension Mixer {
    /// Tonight on the clock. A running timer is laid out from when it was set; otherwise the night
    /// is shown as if it started at `now`.
    func span(fadeSeconds: Int, now: Date) -> NightSpan {
        if let endsAt, let timerMinutes {
            return NightSpan(start: endsAt.addingTimeInterval(-Double(timerMinutes) * 60), timerMinutes: timerMinutes, fadeSeconds: fadeSeconds)
        }
        return NightSpan(start: now, timerMinutes: timerMinutes, fadeSeconds: fadeSeconds)
    }

    /// How far a running timer has got, 0...1; nil when nothing counts down.
    var timerProgress: Double? {
        guard endsAt != nil, let timerMinutes, timerMinutes > 0, let remainingSeconds else { return nil }
        return min(1, max(0, 1 - Double(remainingSeconds) / (Double(timerMinutes) * 60)))
    }

    /// The word before the start time under the band.
    var startWord: String {
        if endsAt != nil { return "Started" }
        return isPlaying || isHeld ? "Now" : "From"
    }
}
