import Foundation
import Observation

/// What the person can change in Settings. Until they change a value, it comes from the
/// onboarding answers: `experience` picks the plan and `eatEnd` (the end of the eating window)
/// the time the fast starts.
/// Saved values are overrides in `UserDefaults`; "Reset data" removes them.
@Observable
final class FastingPreferences {
    private let model: AppModel
    private let defaults: UserDefaults

    private var savedProtocolID: String? { didSet { save(savedProtocolID, Keys.protocolID) } }
    private var savedStartHour: Int? { didSet { save(savedStartHour, Keys.startHour) } }
    private var savedStartMinute: Int? { didSet { save(savedStartMinute, Keys.startMinute) } }
    /// A notification the moment the running fast reaches its goal.
    var endAlert: Bool { didSet { defaults.set(endAlert, forKey: Keys.endAlert) } }
    /// A daily notification at the usual start time.
    var startReminder: Bool { didSet { defaults.set(startReminder, forKey: Keys.startReminder) } }
    /// False until the first hold-to-start succeeds; until then a short tap explains the hold.
    var hasStartedFast: Bool { didSet { defaults.set(hasStartedFast, forKey: Keys.hasStartedFast) } }

    init(model: AppModel, defaults: UserDefaults = .standard) {
        self.model = model
        self.defaults = defaults
        savedProtocolID = defaults.string(forKey: Keys.protocolID)
        savedStartHour = defaults.object(forKey: Keys.startHour) as? Int
        savedStartMinute = defaults.object(forKey: Keys.startMinute) as? Int
        endAlert = defaults.bool(forKey: Keys.endAlert)
        startReminder = defaults.bool(forKey: Keys.startReminder)
        hasStartedFast = defaults.bool(forKey: Keys.hasStartedFast)
    }

    var protocolID: String {
        get {
            if let savedProtocolID, FastingProtocol.isKnown(savedProtocolID) { return savedProtocolID }
            return Self.protocolID(forExperience: model.answer("experience"))
        }
        set { savedProtocolID = newValue }
    }

    var plan: FastingProtocol { FastingProtocol.with(id: protocolID) }

    /// When the fast usually starts: the end of the last meal.
    var startHour: Int { savedStartHour ?? model.profile.eatEnd / 60 }
    var startMinute: Int { savedStartMinute ?? model.profile.eatEnd % 60 }

    func setStartTime(hour: Int, minute: Int) {
        savedStartHour = hour
        savedStartMinute = minute
    }

    /// Back to the onboarding-derived defaults with both notifications off and the hold hint back.
    func reset() {
        savedProtocolID = nil
        savedStartHour = nil
        savedStartMinute = nil
        endAlert = false
        startReminder = false
        hasStartedFast = false
    }

    /// Onboarding "Have you ever tried intermittent fasting?" to a starting plan.
    static func protocolID(forExperience answer: String?) -> String {
        switch answer {
        case "likes": "16:8"
        case "notForMe": "13:11"
        case "curious": "14:10"
        case "notInterested": "12:12"
        default: FastingProtocol.defaultID
        }
    }

    private func save(_ value: (some Any)?, _ key: String) {
        if let value { defaults.set(value, forKey: key) } else { defaults.removeObject(forKey: key) }
    }

    private enum Keys {
        static let protocolID = "fasting.protocolID"
        static let startHour = "fasting.startHour"
        static let startMinute = "fasting.startMinute"
        static let endAlert = "fasting.endAlert"
        static let startReminder = "fasting.startReminder"
        static let hasStartedFast = "fasting.hasStartedFast"
    }
}
