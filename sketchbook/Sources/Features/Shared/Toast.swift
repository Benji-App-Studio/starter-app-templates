import SwiftUI

/// A short confirmation that slides up from the bottom and leaves on its own.
struct Toast: Equatable {
    let symbol: String
    let text: String
}

extension View {
    func toast(_ toast: Binding<Toast?>) -> some View {
        modifier(ToastModifier(toast: toast))
    }
}

private struct ToastModifier: ViewModifier {
    @Binding var toast: Toast?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let toast {
                    Label(toast.text, systemImage: toast.symbol)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.sm)
                        .background(Theme.surface, in: .capsule)
                        .shadow(color: .black.opacity(0.18), radius: 12, y: 4)
                        .padding(.bottom, Theme.Spacing.section * 3)
                        .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: 16)))
                        .accessibilityAddTraits(.isStaticText)
                        .task(id: toast) {
                            AccessibilityNotification.Announcement(toast.text).post()
                            try? await Task.sleep(for: .seconds(2.2))
                            withAnimation(Motion.quick) { self.toast = nil }
                        }
                }
            }
            .animation(Motion.step, value: toast)
    }
}
