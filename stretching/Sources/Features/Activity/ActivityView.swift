import SwiftData
import SwiftUI

/// Your status and points, totals for a week, month, year or all time, recent classes, progress
/// photos and achievements.
struct ActivityView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \ClassSession.startedAt, order: .reverse) private var sessions: [ClassSession]
    @Query private var photos: [ProgressPhoto]
    @Query(sort: \ReportedAchievement.date, order: .reverse) private var reported: [ReportedAchievement]
    @State private var range = ActivityRange.week
    @State private var reporting = false

    private var all: StretchStats { StretchStats(sessions: sessions) }
    private var ranged: StretchStats { all.since(range.start) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                StatusCard(points: all.points)

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Picker("Range", selection: $range) {
                        ForEach(ActivityRange.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    StatGrid(stats: ranged, streak: all.currentStreak, showsCalories: model.tracksCalories)
                    WeekStrip(sessions: sessions)
                }

                if sessions.isEmpty {
                    ContentUnavailableView {
                        Label("No classes yet", systemImage: "figure.flexibility")
                    } description: {
                        Text("Finish a class and your minutes, points and streak show up here.")
                    } actions: {
                        Button("Find a class") { model.tab = .classes }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    RecentSessions(sessions: Array(ranged.sessions.prefix(5)))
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
