import SwiftUI

/// Berry's seed: it grows with the streak, and today's three quests show what keeps it growing.
struct SeedCard: View {
    let streak: Int
    let loggedFood: Bool
    let drankWater: Bool
    let moved: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.md) {
            Art("plant-\(Streak.plantStage(streak: streak))", height: 96)
                .frame(width: 80)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Today's quests")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                quest("Log a meal", done: loggedFood)
                quest("Drink a glass of water", done: drankWater)
                quest("Add an activity", done: moved)
                Text(streak == 0 ? "Log today to plant your seed." : "Your plant grows with your \(streak)-day streak.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.mint, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }

    private func quest(_ title: String, done: Bool) -> some View {
        Label {
            Text(title)
                .font(Theme.Typeface.callout)
                .foregroundStyle(done ? Theme.muted : Theme.body)
                .strikethrough(done)
        } icon: {
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(done ? Theme.tick : Theme.muted)
        }
        .accessibilityValue(done ? "Done" : "To do")
    }
}
