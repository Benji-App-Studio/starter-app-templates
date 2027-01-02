import SwiftData
import SwiftUI

/// Picks the page: first run, then the hard paywall until entitled, then the app, with the player on top.
/// Pages never open each other; they change `AppModel` and this view follows. A bellows of paper closes
/// over the old page and opens on the new one, while the instrument flies to its new place.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(Profile.self) private var profile
    @Environment(InstrumentStage.self) private var stage
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    /// The page on the screen. It follows `AppModel.screen` after the cover has closed.
    @State private var shown: AppModel.Screen?
    @State private var closed = 0.0
    @State private var coverColor = Theme.page
    /// The cover already has the color of the next page, also when one of them is dark and the other light.
    @State private var coverScheme = ColorScheme.light

    var body: some View {
        ZStack {
            if let shown {
                page(shown)
                    .accessibilityHidden(stage.isMoving)
            }
            FoldCover(closed: reduceMotion ? 1 : closed, color: coverColor)
                .environment(\.colorScheme, coverScheme)
                .opacity(reduceMotion ? closed : 1)
                .allowsHitTesting(stage.isMoving)
            if let flight = stage.flight {
                Concertina(level: flight.level, paper: flight.paper)
                    .frame(width: flight.frame.width, height: flight.frame.height)
                    .position(x: flight.frame.midX, y: flight.frame.midY)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
        .background(Theme.page.ignoresSafeArea())
        .tint(Theme.accent)
        .preferredColorScheme(scheme)
        .onAppear { if shown == nil { shown = model.screen } }
        .onChange(of: model.screen) { Task { await follow() } }
        .onChange(of: scenePhase) { _, phase in if phase == .active { opened() } }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in model.refreshDay() }
    }

    /// Reminders that were refused and then allowed in iPhone Settings are planned here.
    private func opened() {
        model.refreshDay()
        guard model.onboardingDone, let reminders = try? context.fetch(FetchDescriptor<Reminder>()) else { return }
        Task { await Reminders.plan(reminders) }
    }

    @ViewBuilder
    private func page(_ screen: AppModel.Screen) -> some View {
        switch screen {
        case .firstRun: FirstRunView()
        case .paywall: PaywallView()
        case .app: MainView()
        case .player(let plan): PlayerView(plan: plan, profile: profile)
        }
    }

    private var scheme: ColorScheme? { shown.flatMap { scheme(of: $0) } }

    private func scheme(of screen: AppModel.Screen) -> ColorScheme? {
        if case .player = screen, let room = profile.backdrop.colorScheme { return room }
        return model.appearance.colorScheme
    }

    /// What the iPhone itself is set to, also while a page asks for another look.
    private var phoneScheme: ColorScheme {
        let screen = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.screen }.first
        return screen?.traitCollection.userInterfaceStyle == .dark ? .dark : .light
    }

    // MARK: Going to another page

    /// Goes to the page that `AppModel` asks for, and on to the next one if that changed on the way.
    private func follow() async {
        guard !stage.isMoving else { return }
        stage.isMoving = true
        defer { stage.isMoving = false }
        while shown != model.screen { await move(to: model.screen) }
    }

    private func move(to next: AppModel.Screen) async {
        let from = shown.map(spot) ?? spot(next), to = spot(next)
        if case .player = next { coverColor = profile.backdrop.ground } else { coverColor = Theme.page }
        coverScheme = scheme(of: next) ?? phoneScheme
        // The patterns and the book have no instrument: there it stays under the cover.
        let flies = !reduceMotion && (next != .app || model.tab == .breathe)
        if flies, let frame = stage.frames[from] {
            stage.flight = .init(frame: frame, level: stage.level, paper: stage.paper)
        }
        withAnimation(reduceMotion ? Motion.still : Motion.cover) {
            closed = 1
            stage.flight?.level = PaperedConcertina.rest
        }
        try? await Task.sleep(for: Motion.coverTime)
        stage.frames[to] = nil
        shown = next
        // The new page has to lay out its instrument before the old one can fly there.
        for _ in 0..<20 where flies && stage.frames[to] == nil { try? await Task.sleep(for: .milliseconds(16)) }
        try? await Task.sleep(for: .milliseconds(flies ? 32 : 120))
        withAnimation(reduceMotion ? Motion.still : Motion.flight) {
            closed = 0
            if let frame = stage.frames[to] { stage.flight?.frame = frame }
        }
        try? await Task.sleep(for: Motion.flightTime)
        stage.flight = nil
    }

    private func spot(_ screen: AppModel.Screen) -> InstrumentStage.Spot {
        switch screen {
        case .firstRun: .firstRun
        case .paywall: .paywall
        case .app: .breathe
        case .player: .player
        }
    }
}
