import Foundation
import Observation

/// The length of the candle, the usual time to light it, and the two reminders. What was never changed comes from the
/// answers of the first start: `experience` gives the length, `eatEnd` (the last bite) the time.
@Observable
final class FastingPreferences {
    private let model: AppModel
    private let defaults: UserDefaults

    private var savedProtocolID: String? { didSet { save(savedProtocolID, Keys.protocolID) } }
    private var savedStartHour: Int? { didSet { save(savedStartHour, Keys.startHour) } }
    private var savedStartMinute: Int? { didSet { save(savedStartMinute, Keys.startMinute) } }
    /// A notification the moment the candle is out.
    var endAlert: Bool { didSet { defaults.set(endAlert, forKey: Keys.endAlert) } }
    /// A notification at the usual start time, on days without a candle.
    var startReminder: Bool { didSet { defaults.set(startReminder, forKey: Keys.startReminder) } }
    /// False until the first candle was lit; until then a short tap explains the hold.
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
            let id = savedProtocolID.flatMap { FastingProtocol.isKnown($0) ? $0 : nil } ?? Self.protocolID(forExperience: model.answers[Profile.Key.experience])
            // With care a longer candle from before is never lit again.
            let limit = model.profile.longestHours
            return FastingProtocol.with(id: id).fastHours <= limit ? id : FastingProtocol.nearest(to: Double(limit), upTo: limit).id
        }
        set { savedProtocolID = newValue }
    }

    var plan: FastingProtocol { FastingProtocol.with(id: protocolID) }

    /// The saved length is longer than what the answers about health allow.
    var isShortenedForCare: Bool {
        guard model.profile.needsCare, let savedProtocolID else { return false }
        return FastingProtocol.with(id: savedProtocolID).fastHours > model.profile.longestHours
    }

    /// When the candle is usually lit: after the last bite.
    var startHour: Int { savedStartHour ?? model.profile.eatEnd / 60 }
    var startMinute: Int { savedStartMinute ?? model.profile.eatEnd % 60 }

    /// The usual start as a date, for a time picker.
    var startTime: Date {
        get { FastCalendar.time(hour: startHour, minute: startMinute) }
        set {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            savedStartHour = parts.hour ?? 20
            savedStartMinute = parts.minute ?? 0
        }
    }

    /// The next time the candle should be lit, or the one that passed less than two hours ago.
    func nextStart(after now: Date) -> Date {
        let recent = FastCalendar.nextOccurrence(hour: startHour, minute: startMinute, after: now.addingTimeInterval(-2 * 3600))
        return recent
    }

    var reminders: ReminderState {
        ReminderState(atGoal: endAlert, atStart: startReminder, startHour: startHour, startMinute: startMinute, hours: plan.fastHours)
    }

    /// Back to what the answers say, with both reminders off.
    func reset() {
        savedProtocolID = nil
        savedStartHour = nil
        savedStartMinute = nil
        endAlert = false
        startReminder = false
        hasStartedFast = false
    }

    /// The length for people who never chose one.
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
