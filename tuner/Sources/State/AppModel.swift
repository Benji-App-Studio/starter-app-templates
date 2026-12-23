import Observation
import SwiftUI

/// The small persisted state the root view routes on, the tuner's setup and the preferences.
/// Lesson completions and chord game scores live in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    /// The paywall is soft: once closed (or bought) the pages after onboarding do not come back.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }

    /// The instrument and tuning on the Tuner tab, first picked in onboarding.
    var instrumentID: String { didSet { defaults.set(instrumentID, forKey: Keys.instrumentID) } }
    var tuningID: String { didSet { defaults.set(tuningID, forKey: Keys.tuningID) } }
    /// Auto picks the string nearest the note heard; off, the tuner listens for the tapped string.
    var autoMode: Bool { didSet { defaults.set(autoMode, forKey: Keys.autoMode) } }
    /// Reference pitch for A4 in hertz.
    var referencePitch: Int { didSet { defaults.set(referencePitch, forKey: Keys.referencePitch) } }
    /// Mirrors chord diagrams and the headstock for left-handed players.
    var leftHanded: Bool { didSet { defaults.set(leftHanded, forKey: Keys.leftHanded) } }
    var hapticsOn: Bool { didSet { defaults.set(hapticsOn, forKey: Keys.hapticsOn) } }
    /// The first visit to the tuner shows "Start tuning by playing a string" until a note is heard.
    var tunerIntroSeen: Bool { didSet { defaults.set(tunerIntroSeen, forKey: Keys.tunerIntroSeen) } }
    /// Streak goal in days from "Commit to learning!", 0 until picked.
    var streakGoal: Int { didSet { defaults.set(streakGoal, forKey: Keys.streakGoal) } }
    var reminder: DailyReminder {
        didSet {
            defaults.set(reminder.isOn, forKey: Keys.reminderOn)
            defaults.set(reminder.hour, forKey: Keys.reminderHour)
            defaults.set(reminder.minute, forKey: Keys.reminderMinute)
        }
    }

    /// Navigation inside the app. Not persisted.
    var tab: AppTab = .tuner
    /// A paywall opened from inside the app (a locked tuning, course or chord set, Settings).
    var presentedPaywall: PaywallEntry?

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        return paywallDismissed ? .app : .paywall
    }

    var instrument: Instrument { InstrumentLibrary.instrument(id: instrumentID) }
    var tuning: Tuning { instrument.tuning(id: tuningID) }
    var a4: Double { Double(referencePitch) }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        entitled = defaults.bool(forKey: Keys.entitled)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        instrumentID = defaults.string(forKey: Keys.instrumentID) ?? InstrumentLibrary.guitar.id
        tuningID = defaults.string(forKey: Keys.tuningID) ?? InstrumentLibrary.guitar.standard.id
        autoMode = defaults.object(forKey: Keys.autoMode) as? Bool ?? true
        referencePitch = defaults.object(forKey: Keys.referencePitch) as? Int ?? 440
        leftHanded = defaults.bool(forKey: Keys.leftHanded)
        hapticsOn = defaults.object(forKey: Keys.hapticsOn) as? Bool ?? true
        tunerIntroSeen = defaults.bool(forKey: Keys.tunerIntroSeen)
        streakGoal = defaults.integer(forKey: Keys.streakGoal)
        reminder = DailyReminder(
            isOn: defaults.bool(forKey: Keys.reminderOn),
            hour: defaults.object(forKey: Keys.reminderHour) as? Int ?? 19,
            minute: defaults.object(forKey: Keys.reminderMinute) as? Int ?? 0
        )
    }

    // MARK: Tuner setup

    /// Picks an instrument and its standard tuning.
    func select(_ instrument: Instrument) {
        instrumentID = instrument.id
        tuningID = instrument.standard.id
    }

    // MARK: Access

    /// Standard tuning on every instrument is free; the alternate tunings are Pro.
    func canUse(_ tuning: Tuning, of instrument: Instrument) -> Bool {
        entitled || tuning.id == instrument.standard.id
    }

    func canOpen(_ course: Course) -> Bool {
        entitled || course.isFree
    }

    func canPlay(_ set: ChordSet) -> Bool {
        entitled || set.isFree
    }

    /// Locked content opens the plans as a sheet.
    func presentPaywall() {
        guard !entitled else { return }
        presentedPaywall = .plans
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        entitled = false
        paywallDismissed = false
        select(InstrumentLibrary.guitar)
        autoMode = true
        referencePitch = 440
        leftHanded = false
        hapticsOn = true
        tunerIntroSeen = false
        streakGoal = 0
        reminder = DailyReminder()
        tab = .tuner
        presentedPaywall = nil
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let entitled = "app.entitled"
        static let paywallDismissed = "app.paywallDismissed"
        static let instrumentID = "app.instrumentID"
        static let tuningID = "app.tuningID"
        static let autoMode = "app.autoMode"
        static let referencePitch = "app.referencePitch"
        static let leftHanded = "app.leftHanded"
        static let hapticsOn = "app.hapticsOn"
        static let tunerIntroSeen = "app.tunerIntroSeen"
        static let streakGoal = "app.streakGoal"
        static let reminderOn = "app.reminderOn"
        static let reminderHour = "app.reminderHour"
        static let reminderMinute = "app.reminderMinute"
    }
}
