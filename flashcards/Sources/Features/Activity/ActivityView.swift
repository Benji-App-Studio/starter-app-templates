import SwiftData
import SwiftUI

/// What was done and what is coming: the streak, today's goal, the next seven days and the calendar.
struct ActivityView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(AppModel.self) private var model
    @Query private var reviews: [ReviewLog]
    @Query(filter: #Predicate<Deck> { !$0.isArchived }) private var decks: [Deck]
    @State private var showsGoal = false

    /// Different cards, so a card that was missed and answered again counts once.
    private var studiedToday: Int {
        Set(reviews.filter { Calendar.current.isDateInToday($0.date) }.map(\.cardID)).count
    }

    var body: some View {
        let streak = Streak(dates: reviews.map(\.date))
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                StreakPanel(streak: streak)
                goalPanel
                ForecastPanel(forecast: Forecast(cards: decks.flatMap(\.activeCards), days: 7))
                MonthCalendar(streak: streak)
                    .padding(.vertical, Theme.Spacing.sm)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.flashcard))
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
        }
        .background(Theme.background)
        .navigationTitle("Activity")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showsGoal) { DailyGoalSheet() }
    }

    private var goalPanel: some View {
        Button { showsGoal = true } label: {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                    : AnyLayout(HStackLayout())
                layout {
                    Text(studiedToday >= model.dailyGoal ? "Goal reached" : "Today's goal")
                        .font(Theme.Typeface.title)
                    if !typeSize.isAccessibilitySize { Spacer() }
                    Text("Change")
                        .font(Theme.Typeface.callout.weight(.semibold))
                }
                GoalCards(studied: studiedToday, goal: model.dailyGoal)
            }
            .foregroundStyle(.white)
            .padding(Theme.Spacing.lg)
            .background(Theme.today, in: .rect(cornerRadius: Theme.Radius.flashcard))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Changes the daily goal")
    }
}
