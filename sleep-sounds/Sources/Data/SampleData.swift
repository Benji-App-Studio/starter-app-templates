#if DEBUG
import Foundation
import SwiftData

/// Development only: fills the saved mixes and the sleep log so every screen can be seen full.
enum SampleData {
    /// Hearted sounds, so Favorites and the grid's hearts are filled.
    static let favorites: Set<String> = [SoundID.rain.rawValue, SoundID.campfire.rawValue, SoundID.ocean.rawValue, SoundID.brownNoise.rawValue]

    private static let mixes: [(name: String, sounds: [MixSound], timerMinutes: Int?)] = [
        (name: "Rainy window", sounds: [MixSound(id: .rain, volume: 0.8), MixSound(id: .brownNoise, volume: 0.35)], timerMinutes: 45),
        (name: "Hotel room", sounds: [MixSound(id: .fan, volume: 0.7), MixSound(id: .pinkNoise, volume: 0.4)], timerMinutes: nil),
        (name: "Fireside", sounds: [MixSound(id: .campfire, volume: 0.75), MixSound(id: .wind, volume: 0.3), MixSound(id: .crickets, volume: 0.2)], timerMinutes: 60),
    ]

    /// `startHour` 22.5 is 10:30 pm; values under 12 are the small hours after midnight.
    private static let nights: [(daysAgo: Int, startHour: Double, minutes: Int, mix: Int, rating: Rating?)] = [
        (daysAgo: 0, startHour: 23, minutes: 45, mix: 0, rating: nil),
        (daysAgo: 1, startHour: 22.5, minutes: 52, mix: 0, rating: .rested),
        (daysAgo: 2, startHour: 23.5, minutes: 30, mix: 1, rating: .okay),
        (daysAgo: 3, startHour: 23, minutes: 95, mix: 2, rating: .rested),
        (daysAgo: 4, startHour: 0.5, minutes: 40, mix: 0, rating: .rough),
        (daysAgo: 6, startHour: 22, minutes: 61, mix: 1, rating: .rested),
        (daysAgo: 7, startHour: 23, minutes: 48, mix: 0, rating: .okay),
        (daysAgo: 8, startHour: 23.25, minutes: 70, mix: 2, rating: .rested),
        (daysAgo: 9, startHour: 22.75, minutes: 35, mix: 0, rating: .okay),
        (daysAgo: 10, startHour: 23, minutes: 55, mix: 1, rating: .rested),
    ]

    /// Replaces every saved mix and night with the sample set.
    static func load(into context: ModelContext, now: Date = .now, calendar: Calendar = .current) throws {
        try context.delete(model: SavedMix.self)
        try context.delete(model: NightSession.self)

        for (index, mix) in mixes.enumerated() {
            let created = calendar.date(byAdding: .day, value: -index, to: now) ?? now
            context.insert(SavedMix(name: mix.name, sounds: mix.sounds, timerMinutes: mix.timerMinutes, createdAt: created))
        }

        let midnightTonight = calendar.startOfDay(for: now)
        for night in nights {
            // Evenings start on the calendar day before the "daysAgo" midnight; small hours land after it.
            let midnight = calendar.date(byAdding: .day, value: -night.daysAgo, to: midnightTonight) ?? midnightTonight
            let day = night.startHour >= 12 ? calendar.date(byAdding: .day, value: -1, to: midnight) ?? midnight : midnight
            let startedAt = day.addingTimeInterval(night.startHour * 3600)
            let mix = mixes[night.mix]
            context.insert(NightSession(
                startedAt: startedAt,
                endedAt: startedAt.addingTimeInterval(Double(night.minutes) * 60),
                timerMinutes: mix.timerMinutes,
                sounds: mix.sounds,
                rating: night.rating
            ))
        }
        try context.save()
    }
}
#endif
