import Foundation

/// Turns the onboarding answers into the first mix and timer. The question and option ids here
/// must match `OnboardingConfig`.
enum NightPlanner {
    private static let startingMixes: [String: [MixSound]] = [
        "rain": [MixSound(id: .rain, volume: 0.8), MixSound(id: .brownNoise, volume: 0.35)],
        "steady": [MixSound(id: .pinkNoise, volume: 0.7), MixSound(id: .fan, volume: 0.4)],
        "deep": [MixSound(id: .brownNoise, volume: 0.8), MixSound(id: .lowDrone, volume: 0.35)],
        "nature": [MixSound(id: .ocean, volume: 0.8), MixSound(id: .wind, volume: 0.4)],
    ]

    private static let soundReasons: [String: String] = [
        "rain": "Rain up front, brown noise underneath to fill the gaps",
        "steady": "Pink noise for an even room, a fan for texture",
        "deep": "Brown noise for weight, a drone to round it off",
        "nature": "Slow ocean swells with wind moving over them",
    ]

    private static let goalReasons: [String: String] = [
        "fall-asleep": "A fade-out, so the room is quiet once you are asleep",
        "stay-asleep": "No timer: it plays softly until morning so a waking moment stays covered",
        "block-noise": "White noise added to cover traffic and voices",
        "wind-down": "Soft levels, gentle enough to read or rest to",
    ]

    /// Minutes of play for each answer, with room beyond the time the person says they need.
    private static let timers: [String: Int] = [
        "quick": 30,
        "half-hour": 45,
        "hour": 75,
        "longer": 90,
    ]

    static func plan(for answers: [String: String]) -> NightPlan {
        let goal = answers["goal"] ?? "fall-asleep"
        let soundAnswer = answers["sounds"] ?? "rain"
        let base = startingMixes[soundAnswer] ?? startingMixes["rain"] ?? []

        // Winding down is listening while awake, so the levels sit a quarter lower.
        var sounds = base.map { sound in
            goal == "wind-down"
                ? MixSound(id: sound.id, volume: (sound.volume * 75).rounded() / 100)
                : sound
        }
        if goal == "block-noise", !sounds.contains(where: { $0.id == .whiteNoise }) {
            // Masking needs energy in the higher band, which only white noise carries.
            sounds.append(MixSound(id: .whiteNoise, volume: 0.5))
        }

        let timerMinutes: Int? = goal == "stay-asleep"
            ? nil
            : timers[answers["fallAsleepTime"] ?? ""] ?? 45

        var reasons = [
            soundReasons[soundAnswer] ?? soundReasons["rain"] ?? "",
            goalReasons[goal] ?? goalReasons["fall-asleep"] ?? "",
        ]
        if let timerMinutes {
            reasons.append("\(timerMinutes) minutes of play, with room past the time you take to drift off")
        }

        return NightPlan(
            sounds: sounds,
            timerMinutes: timerMinutes,
            title: SoundLibrary.describe(sounds),
            reasons: reasons
        )
    }
}
