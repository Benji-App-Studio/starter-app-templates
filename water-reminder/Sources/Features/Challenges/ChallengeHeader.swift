import SwiftUI

/// The colour block at the top of a challenge: label, title, tagline and the character.
struct ChallengeHeader: View {
    let challenge: Challenge

    var body: some View {
        let tint = Color(light: challenge.color, dark: challenge.color)
        ZStack(alignment: .bottomTrailing) {
            tint
            Image(challenge.critter.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 190)
                .offset(x: 10, y: 30)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("10-DAY CHALLENGE")
                    .font(Theme.Typeface.tinyLabel)
                    .foregroundStyle(.white.opacity(0.85))
                Text(challenge.title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                Text(challenge.tagline)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.trailing, 150)
            .padding(Theme.Spacing.gutter)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.top, Theme.Spacing.xl)
        }
        .frame(height: 260)
        .clipped()
    }
}
