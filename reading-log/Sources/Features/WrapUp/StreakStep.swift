import SwiftUI

/// "Reading streak": the flame, the days in a row, and the days left to the streak being aimed for.
struct StreakStep: View {
    let streak: Int
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    private var goal: Int { model.streakGoal ?? 7 }
    private var remaining: Int { max(goal - streak, 0) }
    /// Days counted toward the goal; a longer streak still shows the goal as reached.
    private var reached: Int { min(streak, goal) }
    /// Up to six boxes ending at the goal, so the row always fits.
    private var boxes: [Int] {
        let last = max(min(max(reached, 1) + 5, goal), 1)
        return Array(max(last - 5, 1)...last)
    }

    var body: some View {
        WrapUpScaffold(title: "Reading streak") {
            Image(art: .streak)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.badgeArt, height: Theme.Size.badgeArt)
                .scaleEffect(shown || reduceMotion ? 1 : 0.7, anchor: .bottom)
                .opacity(shown ? 1 : 0)
                .accessibilityHidden(true)
            Text("\(streak) day\(streak == 1 ? "" : "s")")
                .font(Theme.Typeface.bigNumber)
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.xl)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(boxes, id: \.self) { day in
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: day <= reached ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(day <= reached ? Theme.forest : Theme.track)
                        Text("\(day)")
                            .font(Theme.Typeface.label)
                            .monospacedDigit()
                            .foregroundStyle(day <= reached ? Theme.ink : Theme.muted)
                    }
                    .frame(maxWidth: .infinity)
                }
                Image(systemName: remaining == 0 ? "gift.fill" : "gift")
                    .font(.title3)
                    .foregroundStyle(Theme.gold)
                    .frame(maxWidth: .infinity)
            }
            .padding(Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .dynamicTypeSize(...Theme.illustrationTypeLimit)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(reached) of \(goal) days")
            Text(remaining == 0
                 ? "You reached your \(goal)-day streak goal!"
                 : "Only \(remaining) more day\(remaining == 1 ? "" : "s") to reach your \(goal)-day streak")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
        .onAppear {
            withAnimation(Motion.screen) { shown = true }
        }
    }
}
