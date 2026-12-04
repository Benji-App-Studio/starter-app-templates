import SwiftUI

/// "Customizing your plan..." — fills for a moment, then moves on by itself.
struct LoaderStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onDone: () -> Void
    @State private var filled = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            Art.nimbusClipboard.image
                .resizable()
                .scaledToFit()
                .frame(maxWidth: Theme.Size.hero, maxHeight: Theme.Size.hero)
            VStack(spacing: Theme.Spacing.sm) {
                Text("Customizing your plan...")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text("Based on what you've shared, we're putting together the right program for you.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
            ProgressBar(value: filled ? 1 : 0.05)
                .animation(reduceMotion ? nil : .smooth(duration: 2.2), value: filled)
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .task {
            filled = true
            try? await Task.sleep(for: Motion.loaderDuration)
            onDone()
        }
    }
}
