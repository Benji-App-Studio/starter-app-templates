import SwiftUI

/// While the system permission alert is up, a small arrow under it points at Allow.
/// It sits in the app below the alert, so it stays put whatever the alert's size.
struct AllowHint: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var nudge = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Image(systemName: "chevron.up")
                .font(.title3.weight(.bold))
                .offset(y: nudge ? -Theme.Spacing.xs : 0)
            Text("Tap Allow")
                .font(Theme.Typeface.micro)
        }
        .foregroundStyle(Theme.ink)
        .dynamicTypeSize(...Theme.TypeCap.glyph)
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(Motion.nudge) { nudge = true }
        }
    }
}
