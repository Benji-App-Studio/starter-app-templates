import SwiftUI

/// A short message that drops in at the top and leaves on its own, like "Saved to favorites".
struct Toast: Equatable {
    let text: String
    let systemImage: String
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
            .overlay(alignment: .top) {
                if let toast {
                    Label(toast.text, systemImage: toast.systemImage)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.background)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.sm)
                        .background(Theme.ink, in: .capsule)
                        .padding(.top, Theme.Spacing.xs)
                        .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: -Motion.rise)))
                        .task(id: toast) {
                            try? await Task.sleep(for: .seconds(Motion.toastSeconds))
                            self.toast = nil
                        }
                        .accessibilityAddTraits(.isStaticText)
                }
            }
            .animation(Motion.step, value: toast)
    }
}
