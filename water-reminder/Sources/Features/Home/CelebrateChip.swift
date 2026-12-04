import SwiftUI

/// Appears on Home once the goal is met: opens the share card.
struct CelebrateChip: View {
    let critter: Critter
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(critter.imageName).resizable().scaledToFit().frame(width: 30, height: 30)
                Text("CELEBRATE\nMY DAY")
                    .font(Theme.Typeface.tinyLabel)
                    .multilineTextAlignment(.leading)
            }
            .foregroundStyle(Theme.onButton)
            .padding(.leading, Theme.Spacing.xs)
            .padding(.trailing, Theme.Spacing.md)
            .frame(height: 48)
            .background(Theme.button, in: .capsule)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Celebrate my day")
    }
}
