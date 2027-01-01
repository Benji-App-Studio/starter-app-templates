import SwiftUI

extension View {
    /// `sensoryFeedback` that stays quiet when "Taps in the hand" is off in Me.
    func haptic<T: Equatable>(_ feedback: SensoryFeedback, trigger: T, enabled: Bool,
                              when condition: @escaping (T, T) -> Bool = { _, _ in true }) -> some View {
        sensoryFeedback(feedback, trigger: trigger) { old, new in enabled && condition(old, new) }
    }
}
