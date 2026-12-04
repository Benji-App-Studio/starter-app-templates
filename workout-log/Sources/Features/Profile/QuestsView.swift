import SwiftData
import SwiftUI

/// Quests: today's and this week's goals with their rewards. Done ones can be claimed for coins and XP.
struct QuestsView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \Workout.startedAt) private var workouts: [Workout]
    @Query private var meals: [Meal]
    @State private var claims = 0

    var body: some View {
        let daily = QuestMath.daily(workouts: workouts, meals: meals)
        let weekly = QuestMath.weekly(workouts: workouts, weeklyGoal: model.weeklyGoal)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                HStack(spacing: Theme.Spacing.md) {
                    Text("\(model.coins.formatted())")
                        .font(Theme.Typeface.numeralMedium)
                        .foregroundStyle(Theme.gold)
                        .contentTransition(.numericText())
                    Text("coins earned so far")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                    Spacer()
                    Mascot(pose: .cheer, size: Theme.Size.profileStreakMascot)
                        .accessibilityHidden(true)
                }
                .accessibilityElement(children: .combine)
                group("Daily quests", footnote: "New ones at midnight.", quests: daily)
                group("Weekly quests", footnote: "New ones every Monday.", quests: weekly)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
            .animation(Motion.step, value: model.claimedQuests)
        }
        .background(Theme.background)
        .navigationTitle("Quests")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: claims)
    }

    private func group(_ title: String, footnote: String, quests: [Quest]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text(footnote)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            ForEach(quests) { quest in
                QuestCard(quest: quest, isClaimed: model.isClaimed(quest.id)) {
                    model.claim(quest.id, coins: quest.coins, xp: quest.xp)
                    claims += 1
                }
            }
        }
    }
}
