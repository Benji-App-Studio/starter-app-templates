import SwiftData
import SwiftUI

/// Progress: streak, breaths and minutes, the Breath Score, the month calendar and recent sessions.
struct ProgressTab: View {
    @Environment(Profile.self) private var profile
    @Query(sort: \BreathSession.date, order: .reverse) private var sessions: [BreathSession]
    @Query(sort: \BreathTest.date, order: .reverse) private var tests: [BreathTest]
    @State private var showTest = false
    @State private var plan: SessionPlan?

    var body: some View {
        let stats = Stats(sessions: sessions)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    HStack(spacing: Theme.Spacing.sm) {
                        StatTile(title: "Day streak", value: stats.streak(), symbol: "flame.fill")
                        StatTile(title: "Breaths", value: stats.totalBreaths, symbol: "wind")
                        StatTile(title: "Minutes", value: stats.totalMinutes, symbol: "clock")
                    }
                    if let feeling = profile.feeling {
                        Label("You started out feeling \(feeling.title.lowercased()).", systemImage: feeling.symbol)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    scoreCard
                    if sessions.isEmpty {
                        empty
                    } else {
                        Text("^[\(stats.minutesThisWeek()) mindful minute](inflect: true) this week")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        MonthCalendar(stats: stats)
                        recent
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(PageBackground())
            .navigationTitle("Progress")
            .sheet(isPresented: $showTest) { BreathTestSheet() }
            .sessionCover($plan)
        }
    }

    private var scoreCard: some View {
        VStack(spacing: Theme.Spacing.md) {
            SectionHeader(title: "Breath Score")
            if let latest = tests.first {
                VStack(spacing: Theme.Spacing.sm) {
                    BreathBloom(size: 200, lineWidth: 1.6) {
                        VStack(spacing: 0) {
                            Text("\(latest.score)")
                                .font(.system(size: 52, weight: .semibold, design: .rounded).monospacedDigit())
                                .lineLimit(1)
                                .minimumScaleFactor(0.5)
                            Text("out of 100")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                        .foregroundStyle(Theme.ink)
                    }
                    .id(latest.persistentModelID)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Breath Score \(latest.score) out of 100")
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text("\(Formats.seconds(latest.seconds)) s breath out")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text(change)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                        Text(latest.date.formatted(date: .abbreviated, time: .omitted))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    .multilineTextAlignment(.center)
                    .accessibilityElement(children: .combine)
                }
                .frame(maxWidth: .infinity)
            } else {
                Text("Time one slow breath out to get a starting score.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(tests.isEmpty ? "Take the breath test" : "Take it again") { showTest = true }
                .font(Theme.Typeface.headline)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                .foregroundStyle(Theme.accent)
                .background(Theme.accent.opacity(0.12), in: .capsule)
        }
        .card()
    }

    private var change: String {
        guard tests.count > 1, let first = tests.last, let latest = tests.first else {
            return "Your first score. Retake it in a week or two."
        }
        let diff = latest.score - first.score
        if diff > 0 { return "Up \(diff) since your first test" }
        if diff < 0 { return "Down \(-diff) since your first test" }
        return "Same as your first test"
    }

    private var empty: some View {
        VStack(spacing: Theme.Spacing.md) {
            ContentUnavailableView("No sessions yet", systemImage: "wind",
                                   description: Text("Finish a session and your streak, breaths and calendar show up here."))
            PrimaryButton(title: "Start a 1-minute breath") {
                plan = .exercise(profile.dailyExercise, minutes: 1)
            }
        }
        .card()
    }

    private var recent: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Recent sessions")
            VStack(spacing: 0) {
                ForEach(sessions.prefix(8)) { session in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(session.title)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Text(session.date.formatted(date: .abbreviated, time: .shortened))
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                        Spacer()
                        Text("\(Formats.clock(session.seconds)), ^[\(session.breaths) breath](inflect: true)")
                            .font(Theme.Typeface.callout.monospacedDigit())
                            .foregroundStyle(Theme.secondary)
                    }
                    .padding(.vertical, Theme.Spacing.sm)
                    .accessibilityElement(children: .combine)
                    if session.id != sessions.prefix(8).last?.id {
                        Divider().overlay(Theme.hairline)
                    }
                }
            }
            .card(padding: Theme.Spacing.md)
        }
    }
}
