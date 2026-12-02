import SwiftUI

/// One quiet capsule in "How was the night?".
struct RatingChoice: View {
    let rating: Rating
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(rating.title)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .background(Theme.surfaceRaised, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .accessibilityHint("Saves how the night went")
    }
}
