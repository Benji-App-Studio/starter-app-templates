import SwiftUI

/// Right after START NOW: "Day one starts now!", the challenge card, TELL FRIENDS and DONE.
struct ChallengeStartedView: View {
    let challenge: Challenge

    @Environment(HydrationSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var confetti = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text("Day one\nstarts now!")
                .font(Theme.Typeface.display)
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.ink)
                .padding(.top, Theme.Spacing.section)
            Text("Finish your hydration goal every day and follow the challenge rule to keep going!")
                .font(Theme.Typeface.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.secondary)
            ChallengeCard(challenge: challenge, status: nil)
            Text(challenge.rule.summary)
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(Color(light: challenge.color, dark: challenge.color))
            Spacer()
            ShareLink(item: "\(challenge.title), a 10-day challenge. I just started it on \(AppConfig.name)!") {
                Label("TELL FRIENDS", systemImage: "gift.fill")
                    .font(Theme.Typeface.buttonLarge)
                    .tracking(0.6)
                    .foregroundStyle(Theme.onButton)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .frame(minWidth: Theme.Size.pillWidth + Theme.Spacing.section, minHeight: Theme.Size.pillButtonLarge)
                    .background(Theme.button, in: .capsule)
            }
            .buttonStyle(PressStyle())
            TextAction(title: "DONE") { dismiss() }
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
