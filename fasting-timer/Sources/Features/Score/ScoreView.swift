import SwiftData
import SwiftUI

/// Score: today's score as a gauge out of 100, what each part contributes and the stats.
struct ScoreView: View {
    @Environment(AppModel.self) private var model
    @Query private var fasts: [Fast]
    @Query private var logs: [DayLog]
    @Query private var meals: [MealEntry]
    @Query private var weights: [WeightEntry]
    @State private var showsStats = false

    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from: .now, by: 60)) { context in
                let score = DailyScore(fasts: fasts, log: logs.first { $0.day == FastCalendar.dayNumber(context.date) },
                                       meals: meals, weights: weights, profile: model.profile, now: context.date)
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                        Text("Score")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        VStack(spacing: Theme.Spacing.sm) {
                            ScoreGauge(score: score.total)
                            Text(message(score.total))
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.muted)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .card(padding: Theme.Spacing.lg)
                        SectionHeader(title: "Today's points")
                        VStack(spacing: Theme.Spacing.sm) {
                            ForEach(score.parts) { part in ScorePartRow(part: part) }
                        }
                        PrimaryButton(title: "See your stats") { showsStats = true }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.xl)
                }
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .statusBarScrim()
            .sheet(isPresented: $showsStats) { StatsSheet() }
        }
    }

    private func message(_ score: Int) -> String {
        switch score {
        case 90...: "Outstanding day. Keep it going!"
        case 60..<90: "A strong day. A few points left to collect."
        case 30..<60: "Good start. Your plan for today shows what's left."
        default: "Every fast, glass and meal you log adds points."
        }
    }
}
