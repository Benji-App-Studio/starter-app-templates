import Foundation
import Observation

/// The person's choices: onboarding answers, favourites and session sound defaults.
/// Small, so it lives in UserDefaults; sessions and tests live in SwiftData.
@Observable
final class Profile {
    var goals: [Goal] { didSet { save(goals.map(\.rawValue), Keys.goals) } }
    var dayTime: DayTime { didSet { save(dayTime.rawValue, Keys.dayTime) } }
    var dailyMinutes: Int { didSet { save(dailyMinutes, Keys.dailyMinutes) } }
    var feeling: Feeling? { didSet { save(feeling?.rawValue, Keys.feeling) } }
    var favorites: [String] { didSet { save(favorites, Keys.favorites) } }
    var tone: Tone { didSet { save(tone.rawValue, Keys.tone) } }
    var soundscape: Soundscape { didSet { save(soundscape.rawValue, Keys.soundscape) } }
    var vibration: Bool { didSet { save(vibration, Keys.vibration) } }
    var voice: Bool { didSet { save(voice, Keys.voice) } }
    var backdrop: Backdrop { didSet { save(backdrop.rawValue, Keys.backdrop) } }
    /// Write finished sessions to Apple Health as mindful minutes. Off until turned on.
    var healthOn: Bool { didSet { save(healthOn, Keys.healthOn) } }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        goals = (defaults.stringArray(forKey: Keys.goals) ?? []).compactMap(Goal.init(rawValue:))
        dayTime = DayTime(rawValue: defaults.string(forKey: Keys.dayTime) ?? "") ?? .morning
        let minutes = defaults.integer(forKey: Keys.dailyMinutes)
        dailyMinutes = minutes > 0 ? minutes : 3
        feeling = Feeling(rawValue: defaults.integer(forKey: Keys.feeling))
        favorites = defaults.stringArray(forKey: Keys.favorites) ?? []
        tone = Tone(rawValue: defaults.string(forKey: Keys.tone) ?? "") ?? .reeds
        soundscape = Soundscape(rawValue: defaults.string(forKey: Keys.soundscape) ?? "") ?? .tide
        vibration = defaults.object(forKey: Keys.vibration) as? Bool ?? true
        voice = defaults.bool(forKey: Keys.voice)
        backdrop = Backdrop(rawValue: defaults.string(forKey: Keys.backdrop) ?? "") ?? .dusk
        healthOn = defaults.bool(forKey: Keys.healthOn)
    }

    /// What lies on the instrument when nothing else was picked: the first breath for the person's goals.
    var dailyExercise: Exercise {
        Catalog.recommended(for: goals).first ?? Catalog.exercises[0]
    }

    func isFavorite(_ id: String) -> Bool { favorites.contains(id) }

    func toggleFavorite(_ id: String) {
        if let index = favorites.firstIndex(of: id) {
            favorites.remove(at: index)
        } else {
            favorites.append(id)
        }
    }

    /// Three breaths to go on with: favorites first, then what fits the goals, without `current`.
    func next(after current: String) -> [Exercise] {
        let liked = favorites.compactMap { Catalog.exercise($0) }
        let fitting = Catalog.recommended(for: goals).filter { !liked.contains($0) }
        return Array((liked + fitting).filter { $0.id != current }.prefix(3))
    }

    /// Forgets the answers and the favorites. Sound and look stay as they are.
    func forgetAnswers() {
        goals = []
        dayTime = .morning
        dailyMinutes = 3
        feeling = nil
        favorites = []
    }

    /// Back to a fresh install's choices.
    func reset() {
        forgetAnswers()
        tone = .reeds
        soundscape = .tide
        vibration = true
        voice = false
        backdrop = .dusk
        healthOn = false
    }

    private func save(_ value: Any?, _ key: String) {
        defaults.set(value, forKey: key)
    }

    private enum Keys {
        static let goals = "profile.goals"
        static let dayTime = "profile.dayTime"
        static let dailyMinutes = "profile.dailyMinutes"
        static let feeling = "profile.feeling"
        static let favorites = "profile.favorites"
        static let tone = "profile.tone"
        static let soundscape = "profile.soundscape"
        static let vibration = "profile.vibration"
        static let voice = "profile.voice"
        static let backdrop = "profile.backdrop"
        static let healthOn = "profile.healthOn"
    }
}
