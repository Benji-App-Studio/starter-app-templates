import SwiftData
import SwiftUI

/// Today's personal plan: the week, the level, and six steps on a timeline. Locked steps open the
/// upgrade; finished ones tick green.
struct PlanTab: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \SessionRecord.date, order: .reverse) private var sessions: [SessionRecord]
    @Query private var completions: [StepCompletion]
    @State private var playing: Routine?
    @State private var lesson: PlanStep?
    /// The session the Before you start sheet opens on.
    @State private var preparing: SessionSlot?
    /// Set by Start training; played once the sheet has gone.
    @State private var pending: Routine?
    /// Set by the sheet's Premium button; the upgrade opens once the sheet has gone.
    @State private var upgradesAfterSheet = false

    private var stats: ProgressStats { ProgressStats(sessions: sessions) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    WeekStrip(activeDays: stats.activeDays)
                    offerBanner
                    levelCard
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        Text("Today's personal plan")
                            .font(Theme.Typeface.title2)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        timeline
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.background)
            .navigationTitle(greeting)
            .toolbarTitleDisplayMode(.inlineLarge)
            .fullScreenCover(item: $playing) { routine in
                PlayerView(routine: routine)
            }
            .sheet(item: $preparing, onDismiss: playPending) { item in
                BeforeStartView(level: stats.level, slot: item.slot, done: stats.slotsDoneToday,
                                isLocked: sessionLocked,
                                onStart: { routine in
                                    pending = routine
                                    preparing = nil
                                },
                                onUpgrade: {
                                    upgradesAfterSheet = true
                                    preparing = nil
                                })
            }
            .sheet(item: $lesson) { step in
                switch step {
                case .muscleTest: MuscleTestView()
                case .quiz: QuizView()
                default: GuideView()
                }
            }
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        return hour < 12 ? "Good morning" : (hour < 18 ? "Good afternoon" : "Good evening")
    }

    private var levelCard: some View {
        HStack(spacing: Theme.Spacing.md) {
            ZStack {
                Circle().stroke(Theme.track, lineWidth: Theme.Spacing.xxs + 2)
                Circle()
                    .trim(from: 0, to: levelProgress)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Spacing.xxs + 2, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .motion(Motion.value, value: levelProgress)
                Text("\(stats.level)")
                    .font(Theme.Typeface.stat.monospacedDigit())
                    .foregroundStyle(Theme.ink)
            }
            .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Level \(stats.level) of \(Program.maxLevel)")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("Long holds: \(Program.holdSeconds(level: stats.level)) seconds")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                Text(stats.daysToNextLevel.map { "\($0) training \($0 == 1 ? "day" : "days") to the next level" }
                     ?? "Top level reached. Keep it up.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.faint)
            }
            Spacer(minLength: 0)
        }
        .card()
        .accessibilityElement(children: .combine)
    }

    private var levelProgress: CGFloat {
        guard stats.daysToNextLevel != nil else { return 1 }
        let into = stats.kegelDays.count - (stats.level - 1) * Program.daysPerLevel
        return CGFloat(into) / CGFloat(Program.daysPerLevel)
    }

    private var timeline: some View {
        let steps = PlanStep.allCases
        let next = steps.first { !isDone($0) && !isLocked($0) }
        return VStack(spacing: 0) {
            ForEach(steps) { step in
                if step == .sessions {
                    PlanStepRow(step: step, isDone: isDone(step), isLocked: false, isNext: next == step,
                                isLast: false, detail: "about \(Program.kegelSession(level: stats.level, slot: 1, rest: model.restSeconds).durationText) each",
                                action: nil) {
                        SessionDots(done: stats.slotsDoneToday, isLocked: sessionLocked, onStart: startSession)
                            .padding(.top, Theme.Spacing.xs)
                    }
                } else {
                    PlanStepRow(step: step, isDone: isDone(step), isLocked: isLocked(step), isNext: next == step,
                                isLast: step == steps.last, detail: detail(step), action: { open(step) }) {
                        EmptyView()
                    }
                }
            }
        }
    }

    private func isDone(_ step: PlanStep) -> Bool {
        switch step {
        case .guide, .muscleTest, .quiz: completions.contains { $0.step == step.rawValue }
        case .sessions: stats.slotsDoneToday.isSuperset(of: model.entitled ? [1, 2] : [1])
        case .core: stats.isDoneToday(.fitness)
        case .breathing: stats.isDoneToday(.breathing)
        }
    }

    private func isLocked(_ step: PlanStep) -> Bool {
        step.isPremium && !model.entitled
    }

    private func sessionLocked(_ slot: Int) -> Bool {
        slot > 1 && !model.entitled
    }

    private func detail(_ step: PlanStep) -> String? {
        switch step {
        case .core: Program.coreRoutine(level: stats.level, rest: model.restSeconds).durationText
        case .breathing: Program.breathing(level: stats.level).durationText
        default: nil
        }
    }

    private func open(_ step: PlanStep) {
        if isLocked(step) { return model.showUpgrade() }
        switch step {
        case .guide, .muscleTest, .quiz: lesson = step
        case .sessions: startSession(stats.slotsDoneToday.contains(1) ? 2 : 1)
        case .core: playing = Program.coreRoutine(level: stats.level, rest: model.restSeconds)
        case .breathing: playing = Program.breathing(level: stats.level)
        }
    }

    private func startSession(_ slot: Int) {
        if sessionLocked(slot) { return model.showUpgrade() }
        preparing = SessionSlot(slot: slot)
    }

    private func playPending() {
        if upgradesAfterSheet {
            upgradesAfterSheet = false
            return model.showUpgrade()
        }
        guard let pending else { return }
        self.pending = nil
        playing = pending
    }

    @ViewBuilder
    private var offerBanner: some View {
        if let deadline = model.offerDeadline, model.offerIsLive() {
            OfferBadge(deadline: deadline) { model.presentedPaywall = .offer }
        }
    }
}
