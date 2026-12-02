import SwiftUI

struct CravingDoneMessage: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Image(systemName: "leaf")
                .font(Theme.Typeface.emblem)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.emblem, height: Theme.Size.emblem)
                .background(Theme.accentWash, in: .circle)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                Text("Still here. Still free.")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                Text("If it is still hanging around, a glass of water, a short walk or a message to someone can carry you the rest of the way.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.xl)
        .frame(maxWidth: .infinity)
    }
}
