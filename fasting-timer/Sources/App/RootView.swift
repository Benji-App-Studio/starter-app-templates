import SwiftData
import SwiftUI

/// One kitchen table from the first page to the last. The first start, the plans and the cutting of the candle happen on
/// it; Shelf, Kitchen and Me slide in front of it.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences
    @Environment(FastLog.self) private var log
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var fasts: [Fast]
    @State private var candle = Candle()
    @State private var clock = DayClock()
    @State private var navigator = Navigator()

    private var showsPlans: Bool { model.stage == .paywall || navigator.priceReason != nil }
    private var isOnTable: Bool { model.stage != .app || showsPlans || navigator.tab == .table }

    /// "With the candle": its light makes the whole app dark while it burns.
    private var look: ColorScheme? {
        model.appearance == .system && candle.isBurning ? .dark : model.appearance.colorScheme
    }

    var body: some View {
        @Bindable var navigator = navigator
        @Bindable var log = log
        let book = FastBook(fasts, today: clock.today)
        GeometryReader { box in
            let layout = TableLayout(size: CGSize(width: box.size.width, height: box.size.height + box.safeAreaInsets.top + box.safeAreaInsets.bottom),
                                     safeTop: box.safeAreaInsets.top, safeBottom: box.safeAreaInsets.bottom)
            ZStack(alignment: .bottom) {
                TableScene(candle: candle, layout: layout)
                front(book, layout)
            }
            // Every layer fills the whole screen; `layout` knows the safe edges.
            .frame(width: layout.size.width, height: layout.size.height)
            .ignoresSafeArea(.container)
        }
        .ignoresSafeArea(.keyboard)
        .sheet(item: $navigator.sheet) { SheetHost(sheet: $0, book: book) }
        .noticeAlert($log.failure)
        .environment(candle)
        .environment(clock)
        .environment(navigator)
        .modifier(LookReader(candle: candle))
        .background { WindowLook(scheme: look).accessibilityHidden(true) }
        .tint(Theme.accentInk)
        .onAppear {
            candle.isMoving = !reduceMotion
            candle.followsCandle = model.appearance == .system
            if model.onboardingDone { candle.show(hours: shownHours(book), startedAt: book.active?.startedAt) }
            if showsPlans { candle.cover(true, animated: false) }
        }
        .onChange(of: reduceMotion) { candle.isMoving = !reduceMotion }
        .onChange(of: model.appearance) {
            candle.followsCandle = model.appearance == .system
            candle.refreshLight()
        }
        .onChange(of: CandleKey(hours: shownHours(book), startedAt: book.active?.startedAt)) { _, new in
            guard model.onboardingDone, !navigator.isCutting else { return }
            candle.show(hours: new.hours, startedAt: new.startedAt)
        }
        .onChange(of: showsPlans) { candle.cover(showsPlans) }
        .onChange(of: model.stage) { _, new in
            if new == .onboarding { candle.welcome() } else if book.active == nil {
                candle.cover(showsPlans)
                if new == .app { candle.plannedStart = nil }
                candle.setTable(hours: preferences.plan.fastHours)
            }
        }
        .onChange(of: model.entitled) { if model.entitled, navigator.priceReason != nil { navigator.closePrice() } }
        .sensoryFeedback(.success, trigger: model.entitled) { _, new in new }
        .onChange(of: isOnTable, initial: true) { candle.isHidden = !isOnTable }
        .onChange(of: scenePhase) {
            guard scenePhase == .active else { return }
            clock.look()
            candle.lookAtClock()
        }
        .onChange(of: clock.now) { candle.lookAtClock(clock.now) }
        .task { await clock.run() }
        .task(id: ReminderKey(state: preferences.reminders, goal: book.active?.goalDate, today: clock.today, isStarted: model.onboardingDone, isActive: scenePhase == .active)) {
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled, model.onboardingDone else { return }
            await Reminders.sync(preferences.reminders, goal: book.active?.goalDate, goalHours: book.active?.goalHours ?? 0)
        }
    }

    @ViewBuilder private func front(_ book: FastBook, _ layout: TableLayout) -> some View {
        if model.stage == .onboarding {
            OnboardingView(layout: layout).transition(.move(edge: .bottom))
        } else if showsPlans {
            PlansView(reason: navigator.priceReason ?? .general, layout: layout, onClose: closePlans)
                .transition(.move(edge: .bottom))
        } else {
            ZStack(alignment: .bottom) {
                pages(book, layout)
                let isAway = navigator.isCutting || candle.isBusy
                TabBar(tab: navigator.tab) { navigator.go($0) }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, layout.barLift)
                    .offset(y: isAway ? layout.foot : 0)
                    .accessibilityHidden(isAway)
            }
            .animation(Motion.arrive, value: candle.isBusy)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }

    @ViewBuilder private func pages(_ book: FastBook, _ layout: TableLayout) -> some View {
        switch navigator.tab {
        case .table:
            ZStack {
                TableView(book: book, layout: layout)
                CutView(isOn: navigator.isCutting, layout: layout, active: book.active)
            }
            .transition(.opacity)
        case .shelf: ShelfView(book: book).safeAreaPadding(.top, layout.safeTop).transition(slide)
        case .kitchen: KitchenView(book: book).safeAreaPadding(.top, layout.safeTop).transition(slide)
        case .me: MeView(book: book).safeAreaPadding(.top, layout.safeTop).transition(slide)
        }
    }

    private var slide: AnyTransition {
        guard !reduceMotion else { return .opacity }
        let right = navigator.direction > 0
        return .asymmetric(insertion: .move(edge: right ? .trailing : .leading), removal: .move(edge: right ? .leading : .trailing))
    }

    private func closePlans() {
        if navigator.priceReason != nil { navigator.closePrice() }
        if model.stage == .paywall { withAnimation(Motion.slide) { model.paywallDismissed = true } }
    }

    private func shownHours(_ book: FastBook) -> Int { book.active?.goalHours ?? preferences.plan.fastHours }

    private struct CandleKey: Equatable {
        let hours: Int
        let startedAt: Date?
    }

    private struct ReminderKey: Equatable {
        let state: ReminderState
        let goal: Date?
        let today: Int
        let isStarted: Bool
    /// The app is away while iOS asks, and while someone allows notifications in Settings. The plan is made after that.
    let isActive: Bool
    }
}

/// Tells the candle which look is on screen, whoever chose it.
private struct LookReader: ViewModifier {
    let candle: Candle
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        content.onChange(of: scheme, initial: true) { candle.setDark(scheme == .dark) }
    }
}
