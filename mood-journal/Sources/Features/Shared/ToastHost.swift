import SwiftUI

extension View {
    /// Shows the current toast at the top. Applied at the root and on each sheet, since sheets cover the root.
    func toastHost() -> some View {
        modifier(ToastHost())
    }
}

private struct ToastHost: ViewModifier {
    @Environment(ToastCenter.self) private var toasts
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            if let message = toasts.message {
                ToastView(message: message)
                    .padding(.top, Theme.Spacing.xs)
                    .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
        .animation(Motion.card, value: toasts.message)
        .sensoryFeedback(.success, trigger: toasts.message) { _, new in new != nil }
    }
}
