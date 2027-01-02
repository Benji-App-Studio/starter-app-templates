import SwiftData
import SwiftUI

/// One windowsill from the first page to the last. The first start grows the plant on it, the plans slide over it, and
/// Calendar, Herbarium and Me lie beside it.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var logs: [DayLog]
    @State private var stage = FlowerStage()
    @State private var clock = DayClock()
    @State private var navigator = Navigator()

    private var showsPlans: Bool { model.stage == .paywall || navigator.priceReason != nil }

    var body: some View {
        @Bindable var navigator = navigator
        let diary = Diary(logs, model: model, today: clock.today)
        GeometryReader { box in
            let screen = Screen(size: CGSize(width: box.size.width, height: box.size.height + box.safeAreaInsets.top + box.safeAreaInsets.bottom),
                                safeTop: box.safeAreaInsets.top, safeBottom: box.safeAreaInsets.bottom)
            ZStack(alignment: .bottom) {
                if model.stage == .onboarding {
                    OnboardingView(screen: screen, diary: diary)
                        // Forward the sill stays where it is; after "Delete everything" a new one comes up.
                        .transition(reduceMotion ? .opacity : .asymmetric(insertion: .move(edge: .bottom), removal: .opacity))
                        .zIndex(1)
                } else {
                    pages(diary, screen).accessibilityHidden(showsPlans)
                    TabBar(tab: navigator.tab) { navigator.go($0) }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.bottom, screen.barLift)
                        .accessibilityHidden(showsPlans)
                }
                if showsPlans {
                    PlansView(reason: navigator.priceReason ?? .general, screen: screen, diary: diary, onClose: closePlans)
                        .transition(reduceMotion ? .opacity : .move(edge: .bottom))
                        .zIndex(2)
                }
            }
            // Every layer fills the whole screen; `screen` knows the safe edges.
            .frame(width: screen.size.width, height: screen.size.height)
            .background(Theme.page)
            .ignoresSafeArea(.container)
        }
        .ignoresSafeArea(.keyboard)
        .sheet(item: $navigator.sheet) { SheetHost(sheet: $0, diary: diary) }
        .fullScreenCover(item: $navigator.routine) { RoutinePlayer(routine: $0) }
        .environment(stage)
        .environment(clock)
        .environment(navigator)
        .background { WindowLook(scheme: model.appearance.colorScheme).accessibilityHidden(true) }
        .tint(Theme.accentInk)
        .onAppear {
            stage.isStill = reduceMotion
            guard model.onboardingDone else { return }
            PeriodKeeper.fill(diary, model: model, in: context)
            open(diary)
        }
        .onChange(of: reduceMotion) { stage.isStill = reduceMotion }
        .onChange(of: FlowerKey(diary)) { old, new in
            guard model.onboardingDone else { return }
            // A new period: the old flower lets go.
            if let start = new.start, let before = old.start, start > before, new.open < old.open {
                Task { await stage.renew(new.petals, open: new.open) }
            } else {
                stage.show(new.petals, open: new.open)
            }
            model.seenDay = clock.today
        }
        .onChange(of: clock.today) { PeriodKeeper.fill(diary, model: model, in: context) }
        .onChange(of: scenePhase) { if scenePhase == .active { clock.look() } }
        .onChange(of: model.entitled) { if model.entitled, navigator.priceReason != nil { navigator.closePrice() } }
        .onChange(of: model.onboardingDone) { if !model.onboardingDone { navigator.reset() } }
        .sensoryFeedback(.success, trigger: model.entitled) { _, new in new }
        .task { await clock.run() }
        .task(id: plan(diary)) {
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled, model.onboardingDone else { return }
            await Reminders.sync(plan(diary))
        }
    }

    private func pages(_ diary: Diary, _ screen: Screen) -> some View {
        ZStack {
            switch navigator.tab {
            case .flower: FlowerView(diary: diary, screen: screen, isCovered: showsPlans).transition(slide)
            case .calendar: CalendarView(diary: diary).safeAreaPadding(.top, screen.safeTop).transition(slide)
            case .herbarium: HerbariumView(diary: diary).safeAreaPadding(.top, screen.safeTop).transition(slide)
            case .me: MeView(diary: diary).safeAreaPadding(.top, screen.safeTop).transition(slide)
            }
        }
    }

    private var slide: AnyTransition {
        guard !reduceMotion else { return .opacity }
        let right = navigator.direction > 0
        return .asymmetric(insertion: .move(edge: right ? .trailing : .leading), removal: .move(edge: right ? .leading : .trailing))
    }

    /// The first look at the flower after a start of the app. Petals of the days since the last look unfold.
    private func open(_ diary: Diary) {
        let count = diary.open
        if let seen = model.seenDay, seen < clock.today, !diary.book.input.isPregnant, let start = diary.book.current?.start {
            stage.unfold(diary.petals(), from: Double(max(0, seen - start + 1)), to: count)
        } else {
            stage.show(diary.petals(), open: count, isAnimated: false)
        }
        model.seenDay = clock.today
    }

    private func closePlans() {
        if navigator.priceReason != nil { navigator.closePrice() }
        if model.stage == .paywall { withAnimation(Motion.slide) { model.paywallDismissed = true } }
    }

    private func plan(_ diary: Diary) -> ReminderPlan {
        let book = diary.book
        return ReminderPlan(period: model.periodReminder, leadDays: model.periodLeadDays, fertile: model.fertileReminder, daily: model.dailyLogReminder,
                            hour: model.reminderHour, isQuiet: model.quietReminders, expectedStart: book.expectedStart, fertileStart: book.fertileWindow?.lowerBound,
                            today: clock.today, isTodayWritten: diary.logs[clock.today]?.hasDetails == true, isActive: scenePhase == .active)
    }

    private struct FlowerKey: Equatable {
        let petals: [Petal], open: Double, start: Day?

        init(_ diary: Diary) {
            petals = diary.petals()
            open = diary.open
            start = diary.book.input.isPregnant ? nil : diary.book.current?.start
        }
    }
}
