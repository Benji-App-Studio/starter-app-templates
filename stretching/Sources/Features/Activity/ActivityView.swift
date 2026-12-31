import SwiftUI
import SwiftData

/// Your mat and how far it takes you, totals for a week, month, year or all time, recent classes,
/// progress photos and achievements.
struct ActivityView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.now) private var now
    @Query(sort: \ClassSession.startedAt, order: .reverse) private var sessions: [ClassSession]
    @Query private var photos: [ProgressPhoto]
    @Query(sort: \ReportedAchievement.date, order: .reverse) private var reported: [ReportedAchievement]
    @State private var range = ActivityRange.week
    @State private var reporting = false

    var body: some View {
        let all = StretchStats(sessions: sessions)
        let ranged = all.since(range.start(at: now))
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                MatStatusCard(sessions: sessions)

                if sessions.isEmpty {
                    PrimaryButton(title: "Find your first class") { model.tab = .classes }
                } else {
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        RangeBoxes(range: $range)
                        StatsCard(stats: ranged, streak: all.currentStreak, bestStreak: all.bestStreak, showsCalories: model.tracksCalories)
                        WeekStrip(sessions: sessions)
                    }
                    RecentSessions(sessions: ranged.sessions)
                }

                ProgressPhotosSection()

                AchievementsSection(stats: all, photoCount: photos.count, reported: reported) {
                    reporting = true
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.value, value: range)
        }
        .navigationTitle("Activity")
        .toolbarTitleDisplayMode(.inlineLarge)
        .sensoryFeedback(.selection, trigger: range)
        .sheet(isPresented: $reporting) { ReportAchievementSheet() }
    }
}
