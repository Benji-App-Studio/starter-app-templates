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
    /// Up to seven boxes ending at the goal, so the row always fits.
    private var boxes: [Int] {
        let first = max(1, min(streak, goal - 5))
        return Array(first...max(first, min(first + 5, goal)))
    }

    var body: some View {
        WrapUpScaffold(title: "Reading streak") {
            Image(systemName: "flame.fill")
                .font(.system(size: Theme.Size.smallArt))
                .foregroundStyle(Theme.gold)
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
                        Image(systemName: day <= streak ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(day <= streak ? Theme.forest : Theme.track)
                        Text("\(day)")
                            .font(Theme.Typeface.label)
                            .monospacedDigit()
                            .foregroundStyle(day <= streak ? Theme.ink : Theme.muted)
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
            .accessibilityLabel("\(streak) of \(goal) days")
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
