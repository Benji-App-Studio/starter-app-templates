import Observation
import SwiftUI

/// The small persisted state the root view routes on, the onboarding answers and the person's
/// coloring preferences. Saved works and custom palettes live in SwiftData and on disk.
@Observable
final class AppModel {
    enum Stage: Hashable {
        case onboarding, paywall, app
    }

    static let maxRecentColors = 9

    var onboardingDone: Bool { didSet { defaults.set(onboardingDone, forKey: Keys.onboardingDone) } }
    /// The first paywall was closed with its X. The app opens; locked pages and brushes bring it back.
    var paywallDismissed: Bool { didSet { defaults.set(paywallDismissed, forKey: Keys.paywallDismissed) } }
    /// Length in days of a trial that was just started and whose timeline screen has not been
    /// closed yet. 0 when there is none.
    var pendingTrialDays: Int { didSet { defaults.set(pendingTrialDays, forKey: Keys.pendingTrialDays) } }
    /// Keyed by the onboarding question id. Multi-select answers are comma separated.
    var answers: [String: String] { didSet { defaults.set(answers, forKey: Keys.answers) } }
    /// Last known entitlement. Refreshed by `PurchaseStore`.
    var entitled: Bool { didSet { defaults.set(entitled, forKey: Keys.entitled) } }
    var appearance: Appearance { didSet { defaults.set(appearance.rawValue, forKey: Keys.appearance) } }

    /// Name shown on My Work. Never leaves the device.
    var profileName: String { didSet { defaults.set(profileName, forKey: Keys.profileName) } }
    /// Hearted page ids.
    var favorites: Set<String> { didSet { defaults.set(Array(favorites), forKey: Keys.favorites) } }
    /// Most recent first.
    var recentColors: [Paint] { didSet { defaults.set(recentColors.map { Int($0.hex) }, forKey: Keys.recentColors) } }
    /// The palette whose swatches sit under the canvas.
    var activePaletteID: String { didSet { defaults.set(activePaletteID, forKey: Keys.activePaletteID) } }
    var lineMode: LineMode { didSet { defaults.set(lineMode.rawValue, forKey: Keys.lineMode) } }
    var twoFingerUndo: Bool { didSet { defaults.set(twoFingerUndo, forKey: Keys.twoFingerUndo) } }
    /// The two how-to cards shown the first time the canvas opens.
    var tutorialSeen: Bool { didSet { defaults.set(tutorialSeen, forKey: Keys.tutorialSeen) } }
    var undoTipSeen: Bool { didSet { defaults.set(undoTipSeen, forKey: Keys.undoTipSeen) } }

    var remindersOn: Bool { didSet { defaults.set(remindersOn, forKey: Keys.remindersOn) } }
    /// Minutes after midnight.
    var reminderMinutes: Int { didSet { defaults.set(reminderMinutes, forKey: Keys.reminderMinutes) } }
    /// Calendar weekdays, 1 for Sunday to 7 for Saturday.
    var reminderDays: Set<Int> { didSet { defaults.set(Array(reminderDays), forKey: Keys.reminderDays) } }

    /// The selected tab. Not persisted: the app opens on Home.
    var tab: AppTab = .home
    /// The chip the Library shows. Nil is "All".
    var libraryFilter: LibraryFilter = .all
    /// Things any screen can raise.
    var presentsPaywall = false
    var canvasRequest: CanvasRequest?

    var stage: Stage {
        if !onboardingDone { return .onboarding }
        // The first paywall stays up after a purchase until the trial timeline is closed.
        if !paywallDismissed && (!entitled || pendingTrialDays > 0) { return .paywall }
        return .app
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        onboardingDone = defaults.bool(forKey: Keys.onboardingDone)
        paywallDismissed = defaults.bool(forKey: Keys.paywallDismissed)
        pendingTrialDays = defaults.integer(forKey: Keys.pendingTrialDays)
        answers = defaults.dictionary(forKey: Keys.answers) as? [String: String] ?? [:]
        entitled = defaults.bool(forKey: Keys.entitled)
        appearance = Appearance(rawValue: defaults.string(forKey: Keys.appearance) ?? "") ?? .system
        profileName = defaults.string(forKey: Keys.profileName) ?? ""
        favorites = Set(defaults.stringArray(forKey: Keys.favorites) ?? [])
        recentColors = (defaults.array(forKey: Keys.recentColors) as? [Int] ?? []).map { Paint(hex: UInt32($0)) }
        activePaletteID = defaults.string(forKey: Keys.activePaletteID) ?? PaletteConfig.defaultID
        lineMode = LineMode(rawValue: defaults.string(forKey: Keys.lineMode) ?? "") ?? .freehand
        twoFingerUndo = defaults.object(forKey: Keys.twoFingerUndo) as? Bool ?? true
        tutorialSeen = defaults.bool(forKey: Keys.tutorialSeen)
        undoTipSeen = defaults.bool(forKey: Keys.undoTipSeen)
        remindersOn = defaults.bool(forKey: Keys.remindersOn)
        reminderMinutes = defaults.object(forKey: Keys.reminderMinutes) as? Int ?? 19 * 60
        reminderDays = Set(defaults.array(forKey: Keys.reminderDays) as? [Int] ?? Array(1...7))
    }

    func answer(_ questionID: String) -> String? {
        answers[questionID]
    }

    /// The ids picked on a multi-select question, in the order the question lists them.
    func choices(_ questionID: String) -> [String] {
        (answers[questionID] ?? "").split(separator: ",").map(String.init)
    }

    func isFavorite(_ page: ColoringPage) -> Bool {
        favorites.contains(page.id)
    }

    /// Returns true when the page is now a favorite.
    @discardableResult
    func toggleFavorite(_ page: ColoringPage) -> Bool {
        if favorites.contains(page.id) {
            favorites.remove(page.id)
            return false
        }
        favorites.insert(page.id)
        return true
    }

    /// Free pages, today's page and everything for subscribers.
    func canColor(_ page: ColoringPage) -> Bool {
        entitled || page.isFree || Library.daily().id == page.id
    }

    func canUse(_ brush: BrushKind) -> Bool {
        entitled || brush.isFree
    }

    func remember(_ paint: Paint) {
        var colors = recentColors.filter { $0 != paint }
        colors.insert(paint, at: 0)
        recentColors = Array(colors.prefix(Self.maxRecentColors))
    }

    /// Applies the quiz answers: the first palette picked becomes the one under the canvas.
    func applyOnboardingAnswers() {
        if let first = choices(OnboardingConfig.paletteQuestionID).first {
            activePaletteID = first
        }
    }

    /// Everything the person made or chose, back to defaults. Routing and the subscription stay.
    func clearPersonalData() {
        favorites = []
        recentColors = []
        profileName = ""
        activePaletteID = choices(OnboardingConfig.paletteQuestionID).first ?? PaletteConfig.defaultID
        remindersOn = false
    }

    /// Back to first launch. Used by the development row in Settings.
    func reset() {
        clearPersonalData()
        answers = [:]
        entitled = false
        paywallDismissed = false
        pendingTrialDays = 0
        tutorialSeen = false
        undoTipSeen = false
        lineMode = .freehand
        twoFingerUndo = true
        activePaletteID = PaletteConfig.defaultID
        tab = .home
        libraryFilter = .all
        presentsPaywall = false
        canvasRequest = nil
        onboardingDone = false
    }

    private enum Keys {
        static let onboardingDone = "app.onboardingDone"
        static let paywallDismissed = "app.paywallDismissed"
        static let pendingTrialDays = "app.pendingTrialDays"
        static let answers = "app.answers"
        static let entitled = "app.entitled"
        static let appearance = "app.appearance"
        static let profileName = "app.profileName"
        static let favorites = "app.favorites"
        static let recentColors = "app.recentColors"
        static let activePaletteID = "app.activePaletteID"
        static let lineMode = "app.lineMode"
        static let twoFingerUndo = "app.twoFingerUndo"
        static let tutorialSeen = "app.tutorialSeen"
        static let undoTipSeen = "app.undoTipSeen"
        static let remindersOn = "app.remindersOn"
        static let reminderMinutes = "app.reminderMinutes"
        static let reminderDays = "app.reminderDays"
    }
}
