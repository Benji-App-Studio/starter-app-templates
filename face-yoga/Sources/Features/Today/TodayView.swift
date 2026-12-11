import SwiftData
import SwiftUI

/// The Today tab: the month, a week strip, the day's progress photo, its steps, time and points,
/// and the skin diary for that day. The note button opens the diary form.
struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \WorkoutSession.date) private var sessions: [WorkoutSession]
    @Query private var entries: [DiaryEntry]
    @Query private var points: [PointsEvent]
    @Environment(\.scenePhase) private var scenePhase
    @State private var selected = Calendar.current.startOfDay(for: .now)
    /// The day the tab last knew as today, to move on when the app comes back on a new day.
    @State private var knownToday = Calendar.current.startOfDay(for: .now)
    @State private var showsDiary = false
    @State private var showsCamera = false
    @State private var photoMenu = false
    @State private var notice: Notice?
    @State private var removals = 0

    private let calendar = Calendar.current
    private var entry: DiaryEntry? { entries.first { $0.day == selected } }
    private var daySessions: [WorkoutSession] { sessions.filter { calendar.isDate($0.date, inSameDayAs: selected) } }
    private var dayPoints: Int { points.filter { calendar.isDate($0.date, inSameDayAs: selected) }.reduce(0) { $0 + $1.points } }
    private var monthMinutes: Int {
        let seconds = sessions.filter { calendar.isDate($0.date, equalTo: selected, toGranularity: .month) }.reduce(0) { $0 + $1.seconds }
        return TrainingStats.minutes(seconds)
    }
    private var markedDays: Set<Date> {
        Set(sessions.map { calendar.startOfDay(for: $0.date) }).union(entries.filter { $0.isLogged || $0.selfieFile != nil }.map(\.day))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text(selected, format: .dateTime.month(.wide).year())
                                .font(Theme.Typeface.title)
                                .foregroundStyle(Theme.ink)
                                .accessibilityAddTraits(.isHeader)
                            Label(monthMinutes == 1 ? "1 minute this month" : "\(monthMinutes) minutes this month", systemImage: "figure.mind.and.body")
                                .font(Theme.Typeface.caption.weight(.medium))
                                .foregroundStyle(Theme.accent)
                                .contentTransition(.numericText())
                        }
                        Spacer()
                        WeekArrows(selected: $selected)
                        Button { showsDiary = true } label: {
                            Image(systemName: "square.and.pencil")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.small))
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("Open the skin diary")
                    }
                    WeekStrip(selected: $selected, marked: markedDays)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.lg)

                ExerciseDayCard(sessions: daySessions, isToday: calendar.isDateInToday(selected)) { model.tab = .exercise }
                    .padding(.horizontal, Theme.Spacing.gutter)

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text("Face Condition").font(Theme.Typeface.title3).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                    PhotoRing(file: entry?.selfieFile) {
                        if entry?.selfieFile == nil { showsCamera = true } else { photoMenu = true }
                    }
                    .frame(maxWidth: .infinity)
                    .confirmationDialog("Progress photo", isPresented: $photoMenu, titleVisibility: .visible) {
                        Button("Retake photo") { showsCamera = true }
                        Button("Remove photo", role: .destructive, action: removePhoto)
                        Button("Cancel", role: .cancel) {}
                    }
                }
                .card()
                .padding(.horizontal, Theme.Spacing.gutter)

                HStack(spacing: Theme.Spacing.sm) {
                    StatTile(title: "Steps", value: "\(daySessions.reduce(0) { $0 + $1.exerciseCount })", symbol: "heart.circle.fill", tint: .blush)
                    StatTile(title: "Time", value: TrainingStats.clock(daySessions.reduce(0) { $0 + $1.seconds }), symbol: "clock.fill", tint: .sky)
                    StatTile(title: "Points", value: "\(dayPoints)", symbol: "star.circle.fill", tint: .butter)
                }
                .padding(.horizontal, Theme.Spacing.gutter)

                DiarySummary(entry: entry) { showsDiary = true }
                    .padding(.horizontal, Theme.Spacing.gutter)
            }
            .padding(.bottom, Theme.Spacing.xl)
            .animation(Motion.quick, value: selected)
        }
        .scrollIndicators(.hidden)
        .topWash()
        .sheet(isPresented: $showsDiary) { DiarySheet(day: selected) }
        .fullScreenCover(isPresented: $showsCamera) {
            SelfieCaptureView(caption: "Position your face within the frame.") { image in
                do {
                    try Journal.savePhoto(image, for: selected, in: context)
                } catch {
                    notice = Notice(title: "Photo not saved", message: error.localizedDescription)
                }
                showsCamera = false
            } onClose: {
                showsCamera = false
            }
        }
        .noticeAlert($notice)
        .sensoryFeedback(.warning, trigger: removals)
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            let today = calendar.startOfDay(for: .now)
            if today != knownToday {
                if selected == knownToday { selected = today }
                knownToday = today
            }
        }
    }

    private func removePhoto() {
        guard let entry else { return }
        Journal.removePhoto(from: entry, in: context)
        removals += 1
    }
}
