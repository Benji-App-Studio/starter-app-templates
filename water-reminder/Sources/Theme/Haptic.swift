import SwiftUI

extension View {
    /// `sensoryFeedback` that stays quiet when haptics are turned off in Settings.
    func haptic<T: Equatable>(_ feedback: SensoryFeedback, trigger: T, enabled: Bool,
                              when condition: @escaping (T, T) -> Bool = { _, _ in true }) -> some View {
        sensoryFeedback(feedback, trigger: trigger) { old, new in enabled && condition(old, new) }
    }
}
