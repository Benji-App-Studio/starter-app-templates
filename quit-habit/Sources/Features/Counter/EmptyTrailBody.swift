import SwiftUI

struct EmptyTrailBody: View {
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            TrailMark()
            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                Text(message)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
            StartCounterButton()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.section)
        .frame(maxWidth: .infinity)
    }
}
