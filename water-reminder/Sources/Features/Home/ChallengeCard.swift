import SwiftUI

/// A challenge on Home: a saturated colour card with its character peeking from the right.
struct ChallengeCard: View {
    let challenge: Challenge
    let status: String?

    var body: some View {
        let tint = Color(light: challenge.color, dark: challenge.color)
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("10-DAY CHALLENGE")
                    .font(Theme.Typeface.tinyLabel)
                    .tracking(0.8)
                    .foregroundStyle(.white.opacity(0.8))
                Text(challenge.title)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(Theme.Scale.line)
                if let status {
                    Text(status)
                        .font(Theme.Typeface.caption2)
                        .foregroundStyle(tint)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, 3)
                        .background(.white, in: .capsule)
                        .padding(.top, Theme.Spacing.xxs)
                }
            }
            Spacer(minLength: Theme.Spacing.xs)
            Image(decorative: challenge.critter.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.challengeCritter)
                .offset(y: Theme.Spacing.md)
        }
        .padding(.leading, Theme.Spacing.lg)
        .padding(.trailing, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.challengeCard)
        .background(tint, in: .rect(cornerRadius: Theme.Radius.card))
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
