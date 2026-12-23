import Observation
import SwiftUI

/// The small persisted state the root view routes on, plus preferences. Journals and pages live
/// in SwiftData.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// The first paywall was closed with its X. The app opens; locked tools and limits bring it back.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    /// Home survey answers, keyed by question id.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// The Home survey has been answered or set aside.
    var surveyDone: Bool { didSet { defaults.set(surveyDone, forKey: Keys.surveyDone) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }

    /// Shown on the profile. Never leaves the device.
    var profileName: String { didSet { defaults.set(profileName, forKey: Keys.profileName) } }
    var profileSince: Date { didSet { defaults.set(profileSince, forKey: Keys.profileSince) } }

    /// A two-finger tap on the page undoes the last stroke.
    var twoFingerUndo: Bool { didSet { defaults.set(twoFingerUndo, forKey: Keys.twoFingerUndo) } }
    /// Exports keep the paper colour and ruling. Off gives a plain white sheet.
    var exportWithPaper: Bool { didSet { defaults.set(exportWithPaper, forKey: Keys.exportWithPaper) } }
    /// The "Start Here" journal sits on the Home shelf.
    var showsStartHere: Bool { didSet { defaults.set(showsStartHere, forKey: Keys.showsStartHere) } }
    /// Ruling for new journals. The Home survey sets it.
    var defaultTemplate: PageTemplate { didSet { defaults.set(defaultTemplate.rawValue, forKey: Keys.defaultTemplate) } }
    var palettes: [Palette] { didSet { defaults.set(try? JSONEncoder().encode(palettes), forKey: Keys.palettes) } }

    var remindersOn: Bool { didSet { defaults.set(remindersOn, forKey: Keys.remindersOn) } }
    /// Minutes after midnight.
    var reminderMinutes: Int { didSet { defaults.set(reminderMinutes, forKey: Keys.reminderMinutes) } }

    /// Private journals opened with the code since launch. Not persisted.
    var privateUnlocked = false

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        // Stays up after a purchase until the success message is closed.
        if !paywallDismissed { return .paywall }
        return .app
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        surveyDone = defaults.bool(forKey: Keys.surveyDone)
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        profileName = defaults.string(forKey: Keys.profileName) ?? ""
        profileSince = defaults.object(forKey: Keys.profileSince) as? Date ?? .now
        twoFingerUndo = defaults.object(forKey: Keys.twoFingerUndo) as? Bool ?? true
        exportWithPaper = defaults.object(forKey: Keys.exportWithPaper) as? Bool ?? true
        showsStartHere = defaults.object(forKey: Keys.showsStartHere) as? Bool ?? true
        defaultTemplate = PageTemplate(rawValue: defaults.string(forKey: Keys.defaultTemplate) ?? "") ?? .plain
        palettes = (defaults.data(forKey: Keys.palettes)).flatMap { try? JSONDecoder().decode([Palette].self, from: $0) } ?? PaletteConfig.defaults
        remindersOn = defaults.bool(forKey: Keys.remindersOn)
        reminderMinutes = defaults.object(forKey: Keys.reminderMinutes) as? Int ?? 19 * 60
        if defaults.object(forKey: Keys.profileSince) == nil { defaults.set(profileSince, forKey: Keys.profileSince) }
    }

    func answer(_ questionID: String) -> String? {
        answers[questionID]
    }

    func canUse(_ tool: DrawingTool) -> Bool {
        entitled || FreeTier.tools.contains(tool)
    }

    func canGet(_ workbook: Workbook) -> Bool {
        entitled || workbook.isFree
    }

    /// `count` is the number of journals that already count toward the limit.
    func canMakeJournal(count: Int) -> Bool {
        entitled || count < FreeTier.journalLimit
    }

    func resetPalettes() {
        palettes = PaletteConfig.defaults
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        answers = [:]
        surveyDone = false
        entitled = false
        paywallDismissed = false
        onboardingDone = false
        privateUnlocked = false
    }

    /// "Delete my data": the profile and preferences go; the subscription stays.
    func eraseProfile() {
        answers = [:]
        surveyDone = false
        profileName = ""
        profileSince = .now
        defaultTemplate = .plain
        privateUnlocked = false
        remindersOn = false
        resetPalettes()
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let paywallDismissed = "app.paywallDismissed"
        static let answers = "app.answers"
        static let surveyDone = "app.surveyDone"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let profileName = "app.profileName"
        static let profileSince = "app.profileSince"
        static let twoFingerUndo = "canvas.twoFingerUndo"
        static let exportWithPaper = "canvas.exportWithPaper"
        static let showsStartHere = "home.showsStartHere"
        static let defaultTemplate = "journal.defaultTemplate"
        static let palettes = "canvas.palettes"
        static let remindersOn = "reminders.on"
        static let reminderMinutes = "reminders.minutes"
    }
}
