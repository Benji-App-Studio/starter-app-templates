import SwiftUI

/// Progress before there is a habit.
struct ProgressEmpty: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach([0.1, 0.25, 0.4, 0.6, 0.8, 1], id: \.self) { LevelDot(level: $0, ink: Theme.accent, size: 36) }
            }
            Text("Days become dots")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            Text("The more you do on a day, the larger its dot. Add a habit on Today to start.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Spacing.section)
    }
}
