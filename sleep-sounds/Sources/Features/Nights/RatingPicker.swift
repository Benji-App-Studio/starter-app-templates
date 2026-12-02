import SwiftUI

/// "How was the night?" with three quiet capsules.
struct RatingPicker: View {
    let onRate: (Rating) -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                prompt
                Spacer(minLength: Theme.Spacing.xs)
                choices
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                prompt
                choices
            }
        }
    }

    private var prompt: some View {
        Text("How was the night?")
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.muted)
    }

    private var choices: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(Rating.allCases) { rating in
                Button { onRate(rating) } label: {
                    Text(rating.title)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.surfaceRaised, in: .capsule)
                        .contentShape(.capsule)
                }
                .buttonStyle(PressStyle())
            }
        }
    }
}
