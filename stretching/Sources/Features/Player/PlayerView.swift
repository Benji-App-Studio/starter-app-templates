import SwiftData
import SwiftUI

/// The full-screen class. Creates the player and Noa's voice, keeps the screen awake, pauses when the
/// app goes to the background, and saves the session (and the program day) when the class ends.
struct PlayerView: View {
    let launch: ClassLaunch
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dismiss) private var dismiss
    @State private var player: ClassPlayer?
    @State private var saved: ClassSession?

    var body: some View {
        ZStack {
            Theme.Player.background.ignoresSafeArea()
            if let player {
                if player.isFinished, let saved {
                    FinishView(session: saved, healthOn: model.healthOn) { close() }
                        .transition(.opacity)
                } else {
                    PlayerScreen(player: player, onEnd: end, onDiscard: close)
                        .transition(.opacity)
                }
            }
        }
        .animation(Motion.screen, value: player?.isFinished)
        .environment(\.colorScheme, .dark)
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
            if player?.holdsDone == 0 { close() } else { save() }
        }
    }

    private func start() {
        guard player == nil else { return }
        let coach = Coach()
        coach.isEnabled = model.voiceCues
        let segments = PlayerSegment.sequence(for: launch.stretchClass, hold: { model.hold($0) },
                                              readySeconds: model.quickTimers ? 3 : 8)
        let player = ClassPlayer(launch: launch, segments: segments, coach: coach)
        self.player = player
        UIApplication.shared.isIdleTimerDisabled = true
        player.start()
    }

    /// Ends early. Keeps the session when at least one hold was finished.
    private func end() {
        guard let player else { return close() }
        player.stop()
        if player.holdsDone > 0 { save() }
        close()
    }

    private func close() {
        player?.stop()
        dismiss()
    }

    private func save() {
        guard saved == nil, let player, player.holdsDone > 0 else { return }
        let seconds = player.activeSeconds
        let item = launch.stretchClass
        let finishedAll = player.isFinished
        let session = ClassSession(
            classID: item.id,
            title: item.title,
            startedAt: player.startedAt,
            endedAt: .now,
            seconds: seconds,
            points: max(1, Int((Double(seconds) / 60).rounded())),
            calories: model.calories(seconds: seconds),
            programID: finishedAll ? launch.programID : nil,
            programDay: finishedAll ? launch.programDay : nil
        )
        context.insert(session)
        try? context.save()
        saved = session
        if model.healthOn {
            let start = session.startedAt
            let end = session.endedAt
            let calories = session.calories
            Task {
                session.savedToHealth = await HealthWriter().save(start: start, end: end, calories: calories)
                try? context.save()
            }
        }
    }
}
