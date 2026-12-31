import SwiftData
import SwiftUI

/// The full-screen class. The room is behind everything: its lights go down when the class starts and
/// come up when it ends. This view makes the player and Noa's voice, keeps the screen awake, pauses
/// when the app goes to the background, and saves the class.
struct PlayerView: View {
    let launch: ClassLaunch
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var player: ClassPlayer?
    @State private var saved: ClassSession?
    @State private var health: HealthSave?
    @State private var dusk = 0.0
    @State private var horizon: CGFloat?
    @State private var hour = RoomHour(at: .now)
    /// True while the class is in the room. It comes in after the page has left, and leaves before the
    /// page comes back.
    @State private var isIn = false

    var body: some View {
        ZStack {
            ClassRoom(hour: hour, dusk: dusk, horizonAt: horizon)
                .ignoresSafeArea()
            if let saved {
                FinishView(session: saved, isWholeClass: player?.isFinished == true, launch: launch, health: health, hour: hour, isLeaving: !isIn) { close() }
                    .transition(.opacity)
            } else if let player {
                PlayerScreen(player: player, horizon: $horizon, isIn: isIn, onEnd: end, onDiscard: close)
                    .environment(\.colorScheme, .dark)
                    .transition(.opacity)
            }
        }
        .background(Theme.Player.background)
        .animation(Motion.step, value: saved?.id)
        .onAppear(perform: start)
        .onDisappear {
            player?.stop()
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { player?.pause() }
        }
        .onChange(of: player?.isFinished) { _, finished in
            guard finished == true else { return }
            if player?.holdsDone.isEmpty == true { close() } else { save() }
        }
        .onChange(of: [model.voiceLevel.rawValue, model.voiceVolume.formatted()]) {
            player?.coach.set(level: model.voiceLevel, volume: model.voiceVolume)
        }
    }

    private func start() {
        guard player == nil else { return }
        let sessions = (try? context.fetchCount(FetchDescriptor<ClassSession>())) ?? 0
        let player = ClassPlayer(launch: launch, parts: model.parts(of: launch.stretchClass),
                                 coach: Coach(level: model.voiceLevel, volume: model.voiceVolume), opening: sessions == 0 ? .hello : .settle)
        self.player = player
        horizon = launch.horizon
        UIApplication.shared.isIdleTimerDisabled = true
        withAnimation(reduceMotion ? Motion.step : Motion.glide) { isIn = true }
        withAnimation(Motion.animation(Motion.light.delay(0.2), reduceMotion: reduceMotion)) { dusk = 1 }
        player.start()
    }

    /// Ends early and keeps what you did.
    private func end() {
        player?.stop()
        save()
    }

    /// Leaves the room as it was, then gives it back to the page that is still under it.
    private func close() {
        guard isIn else { return }
        player?.stop()
        withAnimation(reduceMotion ? Motion.step : Motion.leave) {
            isIn = false
            dusk = 0
            horizon = launch.horizon
        }
        Task {
            try? await Task.sleep(for: Motion.leaving)
            withTransaction(\.disablesAnimations, true) { dismiss() }
        }
    }

    private func save() {
        guard saved == nil, let player, !player.holdsDone.isEmpty else { return close() }
        let seconds = player.stretchedSeconds
        let item = launch.stretchClass
        // A program day is done when most of its class was. Otherwise it stays open.
        let countsForProgram = player.didMostHolds
        let session = ClassSession(
            classID: item.id,
            title: item.title,
            startedAt: player.startedAt,
            endedAt: .now,
            seconds: seconds,
            points: ClassSession.minutes(for: seconds),
            calories: model.calories(seconds: seconds),
            programID: countsForProgram ? launch.programID : nil,
            programDay: countsForProgram ? launch.programDay : nil
        )
        context.insert(session)
        try? context.save()
        saved = session
        withAnimation(Motion.animation(Motion.light, reduceMotion: reduceMotion)) { dusk = 0 }
        if model.healthOn { saveToHealth(session) }
    }

    private func saveToHealth(_ session: ClassSession) {
        health = .saving
        // Health gets the time you stretched, without your pauses.
        let end = session.endedAt
        let start = end.addingTimeInterval(-TimeInterval(session.seconds))
        let calories = session.calories
        Task {
            session.savedToHealth = await HealthWriter().save(start: start, end: end, calories: calories)
            health = session.savedToHealth ? .saved : .failed
            try? context.save()
        }
    }
}
