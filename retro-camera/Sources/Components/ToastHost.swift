import SwiftUI

/// Shows a toast over a screen: it slides out of the top edge and goes back after two seconds.
struct ToastHost: ViewModifier {
    @Binding var toast: Toast?
    let topPadding: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                ZStack {
                    if let toast {
                        ToastBanner(text: toast.text)
                            .padding(.top, topPadding)
                            .transition(Drawer(edge: .top))
                    }
                }
            }
            .animation(Motion.reduced(Motion.drawer, reduceMotion: reduceMotion), value: toast == nil)
            .task(id: toast) {
                guard let toast else { return }
                AccessibilityNotification.Announcement(toast.text).post()
                try? await Task.sleep(for: Motion.toastTime)
                if !Task.isCancelled { self.toast = nil }
            }
    }
}

extension View {
    func toast(_ toast: Binding<Toast?>, topPadding: CGFloat = Theme.Spacing.xs) -> some View {
        modifier(ToastHost(toast: toast, topPadding: topPadding))
    }
}
