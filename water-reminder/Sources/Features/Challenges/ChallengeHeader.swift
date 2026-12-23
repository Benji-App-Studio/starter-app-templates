import SwiftUI

/// The colour block at the top of a challenge: label, title, tagline, TELL FRIENDS and the character
/// standing at the right edge.
struct ChallengeHeader: View {
    let challenge: Challenge

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let tint = Color(light: challenge.color, dark: challenge.color)
        ZStack(alignment: .bottomTrailing) {
            tint
            Image(decorative: challenge.critter.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.challengeHeaderCritter)
                .offset(x: Theme.Spacing.lg)
                .opacity(typeSize.isAccessibilitySize ? 0.35 : 1)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("10-DAY CHALLENGE")
                    .font(Theme.Typeface.tinyLabel)
                    .tracking(0.8)
                    .foregroundStyle(.black.opacity(0.35))
                Text(challenge.title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                Text(challenge.tagline)
                    .font(Theme.Typeface.title3.weight(.medium))
                    .foregroundStyle(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
                ShareLink(item: "\(challenge.title), a 10-day challenge. Staying hydrated with \(AppConfig.name)!") {
                    Label("TELL FRIENDS", systemImage: "gift.fill")
                        .font(Theme.Typeface.label)
                        .tracking(0.6)
                        .foregroundStyle(.white)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .frame(minHeight: Theme.Size.pillButton)
                        .background(.black.opacity(0.14), in: .capsule)
                }
                .buttonStyle(PressStyle())
                .padding(.top, Theme.Spacing.md)
            }
            .padding(.trailing, typeSize.isAccessibilitySize ? 0 : Theme.Size.challengeHeaderText)
            .padding(Theme.Spacing.gutter)
            .padding(.top, Theme.Size.closeButton + Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .clipped()
    }
}
