import Foundation
import Observation

/// Persists `FocusSettings`. Until the user changes something in Settings the values follow the
/// onboarding answers, so the dial matches whatever onboarding picked.
@Observable
final class FocusPreferences {
    private var custom: FocusSettings? {
        didSet { save() }
    }

    @ObservationIgnored private let model: AppModel
    @ObservationIgnored private let defaults: UserDefaults
    private static let key = "focus.settings"

    init(model: AppModel, defaults: UserDefaults = .standard) {
        self.model = model
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.key) {
            custom = try? JSONDecoder().decode(FocusSettings.self, from: data)
        }
    }

    var settings: FocusSettings {
        custom ?? FocusSettings(answers: model.answers)
    }

    var focusMinutes: Int {
        get { settings.focusMinutes }
        set { update { $0.focusMinutes = newValue } }
    }

    var breakMinutes: Int {
        get { settings.breakMinutes }
        set { update { $0.breakMinutes = newValue } }
    }

    var dailyGoal: Int {
        get { settings.dailyGoal }
        set { update { $0.dailyGoal = newValue } }
    }

    var alerts: Bool {
        get { settings.alerts }
        set { update { $0.alerts = newValue } }
    }

    /// Back to the onboarding defaults. Used by "Reset app".
    func reset() {
        custom = nil
    }

    private func update(_ change: (inout FocusSettings) -> Void) {
        var next = settings
        change(&next)
        custom = next
    }

    private func save() {
        if let custom, let data = try? JSONEncoder().encode(custom) {
            defaults.set(data, forKey: Self.key)
        } else {
            defaults.removeObject(forKey: Self.key)
        }
    }
}
