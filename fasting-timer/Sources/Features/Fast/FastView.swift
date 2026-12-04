import SwiftData
import SwiftUI

/// The Fast tab: the plan pill, the big ring with its stages, Start or End, the start and goal
/// times, this week's bars, and Add fast / History.
struct FastView: View {
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences
    @Environment(\.modelContext) private var context
    @Query(sort: \Fast.startedAt, order: .reverse) private var fasts: [Fast]
    @Query private var logs: [DayLog]
    @Query private var meals: [MealEntry]

    @State private var confirmsEnd = false
    @State private var summary: Fast?
    @State private var editor: EditorTarget?
    @State private var showsStats = false
    @State private var starts = 0

    private var running: Fast? { fasts.first(where: \.isRunning) }
    private var achievements: Achievements { Achievements(fasts: fasts, logs: logs, meals: meals, profile: model.profile) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    HStack {
                        AppHeader(achievements: achievements) { showsStats = true }
                        Spacer()
                    }
                    NavigationLink {
                        FastPlanView()
                    } label: {
                        HStack(spacing: Theme.Spacing.xs) {
                            Text("My fast plan").foregroundStyle(Theme.muted)
                            Text(running.map { FastingProtocol.with(id: $0.protocolID).id } ?? preferences.plan.id)
                                .foregroundStyle(Theme.ink)
                            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(Theme.muted)
                        }
                        .font(Theme.Typeface.headline)
                        .lineLimit(1)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.surface, in: .capsule)
                    }
                    .buttonStyle(PressStyle())
                    .dynamicTypeSize(...Theme.denseTypeLimit)

                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        FastDial(fast: running, plan: preferences.plan, now: context.date)
                    }

                    if running != nil {
                        PrimaryButton(title: "End fast", fill: Theme.surface, ink: Theme.danger) { confirmsEnd = true }
                    } else {
                        PrimaryButton(title: "Start fasting", action: start)
                    }

                    FastTimesCard(fast: running, plan: preferences.plan, startHour: preferences.startHour,
                                  startMinute: preferences.startMinute) {
                        if let running { editor = .edit(running) }
                    }

                    WeekCard(fasts: fasts, running: running)

                    HStack(spacing: Theme.Spacing.sm) {
                        tile("Add fast", "plus") { editor = .new }
                        NavigationLink { HistoryView() } label: { tileLabel("History", "clock.arrow.circlepath") }
                            .buttonStyle(PressStyle())
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .statusBarScrim()
            .confirmationDialog("End your fast?", isPresented: $confirmsEnd, titleVisibility: .visible) {
                Button("End fast", role: .destructive, action: end)
            } message: {
                Text(endMessage)
            }
            .sheet(item: $summary) { fast in
                FastSummarySheet(fast: fast, streak: achievements.streak)
            }
            .sheet(item: $editor) { target in
                FastEditorView(target: target, preferences: preferences)
            }
            .sheet(isPresented: $showsStats) { StatsSheet() }
            .sensoryFeedback(.impact(weight: .medium), trigger: starts)
        }
    }

    private var endMessage: String {
        guard let running else { return "" }
        if running.isGoalReached(at: .now) { return "You reached your \(running.goalHours)-hour goal." }
        let left = running.goalInterval - running.duration(at: .now)
        return "You're \(FastFormat.duration(left)) short of your goal. It still counts in your history."
    }

    private func start() {
        let plan = preferences.plan
        guard plan.isFree || model.entitled else {
            model.presentPaywall()
            return
        }
        Task {
            await FastActions.start(plan: plan, context: context, preferences: preferences)
            starts += 1
        }
    }

    private func end() {
        guard let running else { return }
        FastActions.end(running)
        try? context.save()
        summary = running
    }

    private func tile(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { tileLabel(title, symbol) }
            .buttonStyle(PressStyle())
    }

    private func tileLabel(_ title: String, _ symbol: String) -> some View {
        Label(title, systemImage: symbol)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.accent)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
    }
}
