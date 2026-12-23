import SwiftUI

struct HapticModifier<T: Equatable>: ViewModifier {
    @Environment(AppModel.self) private var model
    let feedback: SensoryFeedback
    let trigger: T
    let condition: (T, T) -> Bool

    func body(content: Content) -> some View {
        content.sensoryFeedback(trigger: trigger) { old, new in
            model.hapticsOn && condition(old, new) ? feedback : nil
        }
    }
}
