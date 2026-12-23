import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus the profile from onboarding.
/// Journal entries, folders, boards and challenge runs live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, trialStarted, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// The soft paywall after onboarding was closed; the app opens in its free version.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The trial started from the onboarding paywall and its welcome page has not been closed yet.
    var showsTrialStarted: Bool { didSet { defaults.set(showsTrialStarted, forKey: Keys.showsTrialStarted) } }
    var trialStart: Date? { didSet { defaults.set(trialStart, forKey: Keys.trialStart) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }

    var name: String { didSet { defaults.set(name, forKey: Keys.name) } }
    /// Nil until answered. True for "Yes, I'm just getting started".
    var isNewToJournaling: Bool? { didSet { defaults.set(isNewToJournaling, forKey: Keys.isNew) } }
    var reasons: [String] { didSet { defaults.set(reasons, forKey: Keys.reasons) } }
    var focuses: [Focus] { didSet { defaults.set(focuses.map(\.rawValue), forKey: Keys.focuses) } }
    var reminders: [ReminderSlot] { didSet { save(reminders, key: Keys.reminders) } }
    /// The journal-nudge after an affirmation session was switched off.
    var hidesSessionNudge: Bool { didSet { defaults.set(hidesSessionNudge, forKey: Keys.hidesSessionNudge) } }
    /// Shows the first-session "You are awesome" card only once.
    var sawFirstSessionCard: Bool { didSet { defaults.set(sawFirstSessionCard, forKey: Keys.sawFirstSession) } }
    /// The vision board on screen, by its id string.
    var currentBoardID: String { didSet { defaults.set(currentBoardID, forKey: Keys.currentBoard) } }

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        if showsTrialStarted && entitled { return .trialStarted }
        if entitled || paywallDismissed { return .app }
        return .paywall
    }

    var isPremium: Bool { entitled }

    /// "Nicole" or a friendly stand-in when no name was given.
    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Friend" : trimmed
    }

    /// "Nicole's Journal", or "My Journal" without a name.
    var journalTitle: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "My Journal" : "\(trimmed)'s Journal"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        entitled = defaults.bool(forKey: Keys.entitled)
        showsTrialStarted = defaults.bool(forKey: Keys.showsTrialStarted)
        trialStart = defaults.object(forKey: Keys.trialStart) as? Date
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        name = defaults.string(forKey: Keys.name) ?? ""
        isNewToJournaling = defaults.object(forKey: Keys.isNew) as? Bool
        reasons = defaults.stringArray(forKey: Keys.reasons) ?? []
        focuses = (defaults.stringArray(forKey: Keys.focuses) ?? []).compactMap(Focus.init(rawValue:))
        reminders = Self.complete(Self.load([ReminderSlot].self, key: Keys.reminders, from: defaults) ?? ReminderSlot.defaults)
        hidesSessionNudge = defaults.bool(forKey: Keys.hidesSessionNudge)
        sawFirstSessionCard = defaults.bool(forKey: Keys.sawFirstSession)
        currentBoardID = defaults.string(forKey: Keys.currentBoard) ?? ""
    }

    func reminder(_ kind: ReminderSlot.Kind) -> ReminderSlot {
        reminders[slotIndex(kind)]
    }

    /// Every kind has a slot (see `complete`), so this always finds one.
    func slotIndex(_ kind: ReminderSlot.Kind) -> Int {
        reminders.firstIndex { $0.kind == kind } ?? 0
    }

    /// Adds any reminder kind missing from saved data, in the canonical order.
    private static func complete(_ saved: [ReminderSlot]) -> [ReminderSlot] {
        ReminderSlot.Kind.allCases.map { kind in
            saved.first { $0.kind == kind } ?? ReminderSlot(kind: kind)
        }
    }

    /// Back to first launch. Used by the Reset row in Settings.
    func reset() {
        entitled = false
        paywallDismissed = false
        showsTrialStarted = false
        trialStart = nil
        name = ""
        isNewToJournaling = nil
        reasons = []
        focuses = []
        reminders = ReminderSlot.defaults
        hidesSessionNudge = false
        sawFirstSessionCard = false
        currentBoardID = ""
        onboardingDone = false
    }

    private func save<T: Encodable>(_ value: T, key: String) {
        defaults.set(try? JSONEncoder().encode(value), forKey: key)
    }

    private static func load<T: Decodable>(_ type: T.Type, key: String, from defaults: UserDefaults) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let paywallDismissed = "app.paywallDismissed"
        static let entitled = "app.entitled"
        static let showsTrialStarted = "app.showsTrialStarted"
        static let trialStart = "app.trialStart"
        static let appearance = "app.appearance"
        static let name = "profile.name"
        static let isNew = "profile.isNew"
        static let reasons = "profile.reasons"
        static let focuses = "profile.focuses"
        static let reminders = "profile.reminders"
        static let hidesSessionNudge = "affirm.hidesNudge"
        static let sawFirstSession = "affirm.sawFirstSession"
        static let currentBoard = "vision.currentBoard"
    }
}
