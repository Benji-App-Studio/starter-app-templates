import SwiftUI

/// A short message that drops in at the top of a screen and leaves on its own.
struct Toast: Equatable, Identifiable {
    let id = UUID()
    let symbol: String
    let message: String
}

extension View {
    /// Shows `toast` as a banner at the top while it is non-nil and clears it after a moment.
    func toast(_ toast: Binding<Toast?>) -> some View {
        modifier(ToastPresenter(toast: toast))
    }
}

private struct ToastPresenter: ViewModifier {
    @Binding var toast: Toast?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let toast {
                    ToastBanner(toast: toast)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.xs)
                        .transition(Motion.bannerTransition(reduceMotion: reduceMotion))
                        .task(id: toast.id) {
                            try? await Task.sleep(for: Motion.bannerHold)
                            guard !Task.isCancelled else { return }
                            self.toast = nil
                        }
                }
            }
            .animation(Motion.banner, value: toast)
    }
}

private struct ToastBanner: View {
    let toast: Toast

    var body: some View {
        Label {
            Text(toast.message)
                .font(Theme.Typeface.subheadline.weight(.medium))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: toast.symbol)
                .foregroundStyle(Theme.accent)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isStaticText)
    }
}
