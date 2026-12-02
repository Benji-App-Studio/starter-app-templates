import SwiftUI

/// Before the counter starts, the second elevated surface sits where the craving card will be and
/// holds the one action: when did you stop?
struct StartCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("When did you stop?")
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                Text("Pick today or the day you stopped. Every hour after that adds to your time and your money.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .padding(.horizontal, Theme.Spacing.xxs)
            StartCounterButton()
        }
        .padding(Theme.Spacing.card)
        .elevated()
    }
}
