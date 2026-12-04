import SwiftUI

/// Right after START NOW: "Today's your 1st day!".
struct ChallengeStartedView: View {
    let challenge: Challenge

    @Environment(HydrationSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var confetti = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text("Today's your\n1st day!")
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
            PillButton(title: "DONE") { dismiss() }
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
