import Foundation

/// The ready-made mixes. Covers are the painted night scenes in the asset catalog.
enum MixLibrary {
    static let all: [CuratedMix] = [
        CuratedMix(id: "rainy-window", title: "Rainy window", subtitle: "Rain on the roof, a low fan", cover: "art-window",
                   sounds: [MixSound(id: .rainRoof, volume: 0.8), MixSound(id: .rain, volume: 0.5), MixSound(id: .fan, volume: 0.3)], timerMinutes: 45),
        CuratedMix(id: "moon-lake", title: "Moon over the lake", subtitle: "Slow waves and a soft drone", cover: "sky-lake",
                   sounds: [MixSound(id: .ocean, volume: 0.7), MixSound(id: .lowDrone, volume: 0.3), MixSound(id: .wind, volume: 0.25)], timerMinutes: 60),
        CuratedMix(id: "cabin-fire", title: "Cabin by the fire", subtitle: "Crackling logs, wind in the pines", cover: "art-campfire",
                   sounds: [MixSound(id: .campfire, volume: 0.75), MixSound(id: .wind, volume: 0.4), MixSound(id: .crickets, volume: 0.2)], timerMinutes: 45),
        CuratedMix(id: "summer-meadow", title: "Summer meadow", subtitle: "Crickets and a quiet stream", cover: "art-meadow",
                   sounds: [MixSound(id: .crickets, volume: 0.6), MixSound(id: .stream, volume: 0.45)], timerMinutes: 30),
        CuratedMix(id: "deep-rest", title: "Deep rest", subtitle: "Brown noise under a slow pulse", cover: "sky-hills",
                   sounds: [MixSound(id: .brownNoise, volume: 0.7), MixSound(id: .deltaPulse, volume: 0.25)], timerMinutes: nil),
    ]
}
