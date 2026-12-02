import SwiftUI

/// Digits that roll to their new value, or a plain crossfade with Reduce Motion.
struct NumericTransition: ViewModifier {
    let value: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.contentTransition(reduceMotion ? .opacity : .numericText(value: value))
    }
}

extension View {
    func numericTransition(_ value: Double) -> some View {
        modifier(NumericTransition(value: value))
    }
}
