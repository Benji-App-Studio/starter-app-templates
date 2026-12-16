import SwiftData
import SwiftUI

/// Home: the month-long challenge, your program's days, Help me choose, scheduled classes, the
/// daily stretch, rows picked from your onboarding answers, and new classes.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \ClassSession.startedAt, order: .reverse) private var sessions: [ClassSession]
    @Query(sort: \ScheduledClass.date) private var scheduled: [ScheduledClass]
    @State private var choosing = false

    private var stats: StretchStats { StretchStats(sessions: sessions) }

    private var upcoming: [ScheduledClass] {
        let start = Calendar.current.startOfDay(for: .now)
        return scheduled.filter { $0.date >= start }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                greeting
                if let challenge = Catalog.challenge {
                    ChallengeCard(program: challenge, done: stats.completedDays(of: challenge.id).count)
                }
                if let program = model.activeProgram {
                    ProgramStrip(program: program, completed: stats.completedDays(of: program.id))
                } else if let program = model.recommendedProgram {
                    RecommendedProgramCard(program: program)
                }
                helpMeChoose
                if !upcoming.isEmpty {
                    ScheduledSection(items: upcoming)
                }
                if let daily = Catalog.dailyStretch() {
                    DailyStretchCard(item: daily)
                }
                ForEach(personalRows, id: \.title) { row in
                    ClassStrip(title: row.title, classes: row.classes)
                }
                if model.sleep?.isShort == true, let sleep = Catalog.program("better-sleep"), model.activeProgramID != sleep.id {
                    SleepTipCard(program: sleep)
                }
                if let water = model.water {
                    Label(water.tip, systemImage: "drop.fill")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .card()
                }
                ClassStrip(title: "New classes", classes: Catalog.newClasses, seeAll: "All new")
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .navigationTitle("Home")
        .toolbarTitleDisplayMode(.inlineLarge)
        .sheet(isPresented: $choosing) { HelpMeChooseSheet() }
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(model.name.isEmpty ? "Ready to stretch?" : "Hi, \(model.displayName)")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            if let goal = model.goal {
                Text("Working toward: \(goal.title.lowercased())")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .padding(.top, Theme.Spacing.xs)
    }

    private var helpMeChoose: some View {
        Button { choosing = true } label: {
            HStack(spacing: Theme.Spacing.sm) {
                CoachAvatar(size: Theme.Size.iconWell)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Help me choose a class")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text("Three taps and Noa picks one for right now")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.muted)
            }
            .card()
        }
        .buttonStyle(PressStyle())
    }

    /// Rows that come straight from the onboarding answers: desk days, an active week, and each sport.
    private var personalRows: [(title: String, classes: [StretchClass])] {
        var rows: [(String, [StretchClass])] = []
        if model.routine == .office {
            rows.append(("For your desk days", Catalog.classes(in: .desk)))
        }
        if model.exercise?.isActive == true {
            rows.append(("Recovery for active weeks", Catalog.classes(in: .recovery)))
        }
        for preference in FitnessPreference.allCases where model.preferences.contains(preference) {
            let picks = Catalog.classes.filter { $0.focus == preference.area }
            if !picks.isEmpty, !rows.contains(where: { $0.0 == preference.rowTitle }) {
                rows.append((preference.rowTitle, picks))
            }
            if rows.count >= 4 { break }
        }
        return rows
    }
}
