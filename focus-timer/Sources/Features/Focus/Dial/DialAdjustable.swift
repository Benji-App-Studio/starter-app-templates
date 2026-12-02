import SwiftUI

/// Makes the dial a VoiceOver adjustable control only when it can be turned; read-only dials stay
/// plain elements so swipes do not pretend to change them.
struct DialAdjustable: ViewModifier {
    let minutes: Int
    let onSet: ((Int) -> Void)?

    func body(content: Content) -> some View {
        if let onSet {
            content.accessibilityAdjustableAction { direction in
                let step = direction == .increment ? 1 : -1
                onSet((minutes + step).clamped(to: 1...Theme.Dial.maxMinutes))
            }
        } else {
            content
        }
    }
}
