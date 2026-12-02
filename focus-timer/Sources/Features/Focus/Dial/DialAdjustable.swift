import SwiftUI

/// Makes the dial a VoiceOver adjustable control only when it can be turned; read-only dials stay
/// plain elements so swipes do not pretend to change them.
struct DialAdjustable: ViewModifier {
    let minutes: Int
    let onSet: ((Int) -> Void)?

    func body(content: Content) -> some View {
        if let onSet {
            content
                .accessibilityHint("Swipe up or down to change it by a minute.")
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: onSet((minutes + 1).clamped(to: 1...Theme.Dial.maxMinutes))
                    case .decrement: onSet((minutes - 1).clamped(to: 1...Theme.Dial.maxMinutes))
                    @unknown default: break
                    }
                }
        } else {
            content
        }
    }
}
