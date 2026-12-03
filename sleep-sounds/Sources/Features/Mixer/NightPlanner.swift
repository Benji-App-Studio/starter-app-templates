import Foundation

/// Turns the onboarding answers into the first mix and timer. Uses only free sounds, so the mix
/// plays whether or not the person subscribed. The ids here must match `OnboardingConfig`.
enum NightPlanner {
    /// The first goal picked decides the base of the mix.
    private static let mixes: [String: [MixSound]] = [
        "fall-asleep": [MixSound(id: .rain, volume: 0.8), MixSound(id: .brownNoise, volume: 0.35)],
        "sleep-all-night": [MixSound(id: .pinkNoise, volume: 0.6), MixSound(id: .fan, volume: 0.45)],
        "relax": [MixSound(id: .ocean, volume: 0.75), MixSound(id: .wind, volume: 0.35)],
        "tinnitus": [MixSound(id: .pinkNoise, volume: 0.7), MixSound(id: .rainRoof, volume: 0.4)],
        "kids": [MixSound(id: .whiteNoise, volume: 0.55), MixSound(id: .fan, volume: 0.4)],
        "stress": [MixSound(id: .lowDrone, volume: 0.45), MixSound(id: .ocean, volume: 0.6)],
        "mornings": [MixSound(id: .rain, volume: 0.6), MixSound(id: .wind, volume: 0.3)],
        "focus": [MixSound(id: .brownNoise, volume: 0.7), MixSound(id: .fan, volume: 0.3)],
    ]
    /// The order goals are checked in, matching the onboarding list.
    private static let order = ["fall-asleep", "sleep-all-night", "relax", "tinnitus", "kids", "stress", "mornings", "focus"]

    static func plan(for answers: [String: String]) -> NightPlan {
        let goals = Set((answers["goals"] ?? "").split(separator: ",").map(String.init))
        let first = order.first { goals.contains($0) } ?? "fall-asleep"
        var sounds = mixes[first] ?? mixes["fall-asleep"] ?? []
        // Shift workers sleep by day, when the street is loudest: add white noise to mask it.
        if answers["schedule"] == "shift", !sounds.contains(where: { $0.id == .whiteNoise }) {
            sounds.append(MixSound(id: .whiteNoise, volume: 0.35))
        }
        // Staying asleep means sound until morning; short sleepers get a longer runway.
        let timerMinutes: Int? = goals.contains("sleep-all-night")
            ? nil
            : (answers["hours"] == "under-5" ? 60 : 45)
        return NightPlan(sounds: sounds, timerMinutes: timerMinutes)
    }
}
