import SwiftData
import SwiftUI

/// The Statistics tab: today's three goals, the progress comparison, time per focus area and the
/// training totals with a chart.
struct StatisticsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \WorkoutSession.date) private var sessions: [WorkoutSession]
    @Query(sort: \DiaryEntry.day) private var entries: [DiaryEntry]
    @State private var showsDiary = false
    @State private var showsReminder = false
    @State private var showsCamera = false
    @State private var notice: Notice?

    private var stats: TrainingStats { TrainingStats(sessions: sessions) }
    private var today: Date { Calendar.current.startOfDay(for: .now) }
    private var trainedToday: Bool { sessions.contains { Calendar.current.isDateInToday($0.date) } }
    private var loggedToday: Bool { entries.contains { $0.day == today && $0.isLogged } }
    private var photoEntries: [DiaryEntry] { entries.filter { $0.selfieFile != nil } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    Text("Statistics")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    DailyGoalCard(tasks: [
                        .init(title: "Complete Daily Workout", symbol: "figure.mind.and.body", tint: .butter, isDone: trainedToday) { model.tab = .exercise },
                        .init(title: "Skin Care Diary Log", symbol: "book.closed.fill", tint: .peach, isDone: loggedToday) { showsDiary = true },
                        .init(title: "Create a Habit Reminder", symbol: "bell.fill", tint: .sky, isDone: model.reminderOn) { showsReminder = true },
                    ])
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "Track your progress!")
                        ProgressCompareCard(first: photoEntries.first, latest: photoEntries.count > 1 ? photoEntries.last : nil) {
                            showsCamera = true
                        }
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            SectionHeader(title: "Focus Areas")
                            Text("Time spent on each area. Your focus areas are marked.")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.muted)
                        }
                        FocusAreasGrid(stats: stats, focus: Set(model.profile.areas))
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "Training Statistics")
                        TrainingStatsCard(stats: stats)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .statusBarScrim()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showsReminder) { ReminderSettingsView() }
        }
        .sheet(isPresented: $showsDiary) { DiarySheet(day: today) }
        .fullScreenCover(isPresented: $showsCamera) {
            SelfieCaptureView(caption: "Position your face within the frame.") { image in
                do {
                    try Journal.savePhoto(image, for: .now, in: context)
                } catch {
                    notice = Notice(title: "Photo not saved", message: error.localizedDescription)
                }
                showsCamera = false
            } onClose: {
                showsCamera = false
            }
        }
        .noticeAlert($notice)
    }
}
