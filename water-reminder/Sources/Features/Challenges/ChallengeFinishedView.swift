import SwiftUI

/// All ten days done: the character joins the collection.
struct ChallengeFinishedView: View {
    let challenge: Challenge

    @Environment(HydrationSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var confetti = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text("CHALLENGE COMPLETE")
                .font(Theme.Typeface.tinyLabel)
                .foregroundStyle(Color(light: challenge.color, dark: challenge.color))
                .padding(.top, Theme.Spacing.section)
            Text("You won \(challenge.critter.name)!")
                .font(Theme.Typeface.display)
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.ink)
            Image(decorative: challenge.critter.imageName)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 320)
                .overlay(alignment: .bottomTrailing) {
                    Image(decorative: "trophy")
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.trophy)
                        .offset(x: Theme.Spacing.sm)
                        .accessibilityHidden(true)
                }
            Text("Ten days of goals met and the rule kept. They are in your collection now.")
                .font(Theme.Typeface.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.secondary)
            Spacer()
            PillButton(title: "HOORAY") { dismiss() }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
        .background(Theme.background)
        .overlay { ConfettiBurst(trigger: confetti, enabled: settings.animations).ignoresSafeArea() }
        .onAppear { confetti += 1 }
        .haptic(.success, trigger: confetti, enabled: settings.haptics)
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.sheet)
    }
}
