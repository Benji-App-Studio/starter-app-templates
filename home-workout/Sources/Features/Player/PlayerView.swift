import SwiftData
import SwiftUI

/// The full-screen workout. Creates the player and its voice, keeps the screen awake, pauses when
/// the app goes to the background, and saves the session and its new awards when the workout ends.
struct PlayerView: View {
    let launch: WorkoutLaunch
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var player: WorkoutPlayer?
    @State private var coach: Coach?
    @State private var saved: WorkoutSession?
    @State private var newAwards: [Award] = []
    @State private var showsFinish = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            if let player {
                if showsFinish, let saved {
                    FinishView(session: saved, partner: launch.partner, awards: newAwards, reachedEnd: player.isFinished) { close() }
                        .transition(.opacity)
                } else {
                    PlayerScreen(player: player, onEnd: end, onDiscard: close)
                        .transition(.opacity)
                }
            }
        }
        .animation(Motion.screen, value: showsFinish)
        .onAppear(perform: start)
        .onDisappear {
            player?.stop()
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { player?.pause() }
        }
        .onChange(of: model.coachLevel) { _, level in coach?.level = level }
        .onChange(of: model.coachVolume) { _, volume in coach?.volume = volume }
        .onChange(of: player?.isFinished) { _, finished in
            guard finished == true else { return }
            if player?.movesDone == 0 {
                close()
            } else {
                save()
                showsFinish = true
            }
        }
    }

    private func start() {
        guard player == nil else { return }
        let coach = Coach(partner: launch.partner, level: model.coachLevel, volume: model.coachVolume)
        self.coach = coach
        let player = WorkoutPlayer(launch: launch, coach: coach, autoContinue: model.autoContinue)
        self.player = player
        UIApplication.shared.isIdleTimerDisabled = true
        player.open()
    }

    /// Ends early and keeps the session. The finish screen comes only when it has an award to show.
    private func end() {
        player?.stop()
        save()
        if newAwards.isEmpty {
            close()
        } else {
            showsFinish = true
        }
    }

    private func close() {
        player?.stop()
        model.launch = nil
    }

    private func save() {
        guard saved == nil, let player, player.movesDone > 0 else { return }
        let session = WorkoutSession(
            startedAt: player.startedAt ?? .now,
            endedAt: .now,
            workoutID: launch.workout.id,
            title: launch.workout.title,
            seconds: player.activeSeconds,
            movesDone: player.movesDone,
            movesTotal: player.totalWorkPhases,
            rounds: launch.rounds,
            partner: launch.partner
        )
        context.insert(session)
        let all = (try? context.fetch(FetchDescriptor<WorkoutSession>())) ?? [session]
        newAwards = AwardBook.record(for: all, workoutDays: model.workoutDays, at: session.endedAt, in: context)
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
