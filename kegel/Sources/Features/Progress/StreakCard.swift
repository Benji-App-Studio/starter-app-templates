import SwiftUI

/// The top of Progress: the bronze flame and the day streak, on the dark plinth. With no sessions it
/// says how to light it, so the page is never empty.
struct StreakCard: View {
    let streak: Int
    let hasSessions: Bool
    let onStart: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(decorative: "artFlame")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.planThumb + Theme.Spacing.lg, height: Theme.Size.planThumb + Theme.Spacing.lg)
                .saturation(streak > 0 ? 1 : 0.3)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(streak > 0 ? "\(streak)-day streak" : "No streak yet")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.onStage)
                    .contentTransition(.numericText())
                Text(hasSessions ? (streak > 0 ? "Train again tomorrow to keep it lit." : "Train today to light it again.")
                     : "Your first Kegel session lights the flame.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.onStage.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)
                if !hasSessions {
                    Button("Go to today's plan", action: onStart)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.tapTarget)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.md)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .fill(Theme.stage)
                .overlay(alignment: .leading) {
                    RadialGradient(colors: [Theme.accent.opacity(streak > 0 ? 0.28 : 0.1), .clear],
                                   center: .leading, startRadius: 0, endRadius: Theme.Size.feature)
                }
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(Theme.onStage.opacity(0.12), lineWidth: Theme.Stroke.hairline)
        }
        .accessibilityElement(children: .combine)
    }
}
