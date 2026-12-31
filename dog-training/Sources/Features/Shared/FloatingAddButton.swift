import SwiftUI

/// The white "Add …" pill that floats over the bottom of a list (events, walks, moments), with the
/// page fading out behind it so rows never show through the text.
struct FloatingAddButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: "plus")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.accent)
                .padding(.horizontal, Theme.Spacing.xl)
                .frame(minHeight: Theme.Size.floatingPill)
                .background(Theme.surface, in: .capsule)
                .shadow(color: Theme.shadow, radius: 12, y: 4)
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .padding(.top, Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.xs)
        .frame(maxWidth: .infinity)
        .background {
            LinearGradient(colors: [Theme.background.opacity(0), Theme.background], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
