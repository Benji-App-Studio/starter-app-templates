import AVFoundation
import SwiftData
import SwiftUI

/// The session: the instrument, one word, the seconds as brass studs, and a ticket that gets its holes.
/// One clock (`PlayerModel`) drives everything on the page.
struct PlayerView: View {
    @Environment(AppModel.self) private var model
    @Environment(Profile.self) private var profile
    @Environment(InstrumentStage.self) private var stage
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var sessions: [BreathSession]

    @State private var player: PlayerModel
    @State private var ticket: Ticket?
    @State private var showsSound = false
    /// The row of this session, when the app was left in the middle of it.
    @State private var kept: BreathSession?

    init(plan: SessionPlan, profile: Profile) {
        _player = State(initialValue: PlayerModel(plan: plan, profile: profile))
    }

    var body: some View {
        ZStack {
            profile.backdrop.ground.ignoresSafeArea()
            if let ticket {
                DoneView(ticket: ticket, paper: player.plan.category.paper, from: stage.frames[.player], level: stage.level, toBook: { leave(toBook: true) }, close: { leave(toBook: false) })
                    .transition(reduceMotion ? .opacity : .identity)
            } else {
                session
                    .transition(reduceMotion ? .opacity : .identity)
            }
        }
        .foregroundStyle(Theme.ink)
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .sheet(isPresented: $showsSound, onDismiss: startIfReady) { SoundSheet { player.soundscapeChanged() } }
        .task {
            // Time to sit down while the page opens.
            try? await Task.sleep(for: .seconds(2.4))
            if !Task.isCancelled { startIfReady() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { startIfReady() } else { player.pause() }
            // iOS may end an app that is not on the screen.
            if phase == .background, ticket == nil { keep(seconds: Int(player.elapsed)) }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification).receive(on: RunLoop.main)) { note in
            if note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt == AVAudioSession.InterruptionType.began.rawValue { player.pause() }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification).receive(on: RunLoop.main)) { note in
            // Headphones pulled out: the iPhone must not play on aloud.
            let reason = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
            if reason == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue { player.pause() }
        }
        .onChange(of: player.state) { _, state in if state == .finished { finish(seconds: Int(player.plan.seconds)) } }
        .onChange(of: player.phaseChanges) {
            guard UIAccessibility.isVoiceOverRunning, let phase = player.currentPhase else { return }
            AccessibilityNotification.Announcement(phase.title).post()
        }
        .sensoryFeedback(trigger: player.phaseChanges) { _, _ in
            profile.vibration ? .impact(weight: .medium, intensity: 0.8) : nil
        }
        .sensoryFeedback(trigger: player.pulses) { _, _ in
            profile.vibration ? .impact(flexibility: .soft, intensity: 0.35) : nil
        }
        .onDisappear { player.stop() }
    }

    private var session: some View {
        GeometryReader { proxy in
            TimelineView(.animation(paused: player.state != .running)) { _ in
                let frame = player.frame
                let segment = player.plan.segments[min(frame.segment, player.plan.segments.count - 1)]
                // A set lands with its own paper, and takes that of its first part with the first breath.
                let paper = (player.state == .ready ? player.plan.category : segment.exercise.category).paper
                VStack(spacing: 0) {
                    top(segment)
                    Spacer(minLength: Theme.Spacing.xs)
                    PaperedConcertina(level: reduceMotion ? 0.55 : max(frame.level, player.state == .ready ? PaperedConcertina.rest : 0),
                                      paper: paper, lit: reduceMotion ? frame.level : nil)
                        .animation(Motion.step, value: player.state == .ready)
                        .instrumentSpot(.player)
                        .frame(height: min(310, proxy.size.height * 0.4))
                        .onChange(of: frame.level) { _, now in stage.level = reduceMotion ? 0.55 : now }
                        .onChange(of: paper, initial: true) { _, now in stage.paper = now }
                    PhaseWords(frame: frame, state: player.state)
                        .padding(.top, Theme.Spacing.md)
                    Spacer(minLength: Theme.Spacing.xs)
                    TicketStrip(done: frame.breaths, total: player.plan.breaths)
                    Text("\(Formats.clock(player.remaining)) left")
                        .font(Theme.Typeface.callout.monospacedDigit())
                        .foregroundStyle(Theme.secondary)
                        .padding(.top, Theme.Spacing.xs)
                        .accessibilityLabel("\(player.remaining) seconds left")
                    controls
                        .padding(.top, Theme.Spacing.lg)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
            }
        }
    }

    private func top(_ segment: SessionSegment) -> some View {
        HStack {
            RoundButton(symbol: "xmark", label: "End the session", action: end)
            Spacer(minLength: Theme.Spacing.xs)
            VStack(spacing: 0) {
                Text(segment.exercise.name).font(Theme.Typeface.headline)
                if player.plan.isRoutine {
                    Text(player.plan.title).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                }
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
            Spacer(minLength: Theme.Spacing.xs)
            RoundButton(symbol: "slider.horizontal.3", label: "Sound and light") { showsSound = true }
        }
        .padding(.top, Theme.Spacing.xs)
    }

    private var controls: some View {
        let isRunning = player.state == .running
        return Button {
            if isRunning { player.pause() } else if player.state == .ready { player.start() } else { player.resume() }
        } label: {
            Label(isRunning ? "Pause" : player.state == .ready ? "Start now" : "Go on", systemImage: isRunning ? "pause.fill" : "play.fill")
                .font(Theme.Typeface.headline)
                .contentTransition(.identity)
                .frame(minWidth: 190, minHeight: Theme.Size.primaryButton)
                .background(Theme.ink.opacity(0.09), in: .rect(cornerRadius: Theme.Radius.control))
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .sensoryFeedback(.selection, trigger: isRunning)
    }

    private func startIfReady() {
        if player.state == .ready, !showsSound, UIApplication.shared.applicationState == .active { player.start() }
    }

    // MARK: The end

    private func end() {
        player.stop()
        finish(seconds: Int(player.elapsed))
    }

    /// Saves the session, or brings its row up to date. Less than 30 seconds is not kept.
    @discardableResult
    private func keep(seconds: Int) -> BreathSession? {
        guard seconds >= 30 else { return nil }
        let session = kept ?? BreathSession(date: player.startedAt ?? .now, sourceID: player.plan.sourceID, title: player.plan.title,
                                            seconds: seconds, breaths: player.frame.breaths)
        if kept == nil { context.insert(session) }
        session.seconds = seconds
        session.breaths = player.frame.breaths
        try? context.save()
        kept = session
        return session
    }

    private func finish(seconds: Int) {
        guard ticket == nil else { return }
        let plan = player.plan, breaths = player.frame.breaths
        guard let session = keep(seconds: seconds) else { return leave(toBook: false) }
        let all = sessions.contains(session) ? sessions : sessions + [session]
        let today = BookWeek.pages(of: all)[0]
        model.justPunched = today.holes.last { $0.kind == plan.category && $0.day == today.days.lastIndex { $0 <= session.date } }
        withAnimation(reduceMotion ? Motion.still : Motion.step) {
            ticket = Ticket(title: plan.title, date: session.date, breaths: breaths, seconds: seconds, streak: Stats(sessions: all).streak())
        }
        if profile.healthOn {
            let end = player.stoppedAt ?? .now
            Task { await MindfulMinutes.save(start: end.addingTimeInterval(-Double(seconds)), end: end) }
        }
    }

    private func leave(toBook: Bool) {
        if toBook { model.tab = .book }
        model.playing = nil
    }
}
