import SwiftUI

extension View {
    /// `.sensoryFeedback` tied to a state change, silent when haptics are off in Settings.
    func haptic<T: Equatable>(_ feedback: SensoryFeedback, trigger: T, when condition: @escaping (T, T) -> Bool = { _, _ in true }) -> some View {
        modifier(HapticModifier(feedback: feedback, trigger: trigger, condition: condition))
    }
}
