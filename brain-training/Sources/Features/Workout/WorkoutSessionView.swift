import SwiftData
import SwiftUI

/// The workout played back to back: each game in turn, then the finish screen. Games already
/// finished today are skipped. The day is recorded when the last game is saved.
struct WorkoutSessionView: View {
    let games: [GameKind]
    let startIndex: Int
    let onClose: () -> Void

    @Query private var results: [GameResult]
    @State private var index: Int

    init(games: [GameKind], startIndex: Int, onClose: @escaping () -> Void) {
        self.games = games
        self.startIndex = startIndex
        self.onClose = onClose
        _index = State(initialValue: startIndex)
    }

    var body: some View {
        if index < games.count {
            let game = games[index]
            GamePlayView(
                game: game,
                best: results.filter { $0.gameID == game.rawValue }.map(\.score).max() ?? 0,
                step: WorkoutStep(index: index, total: games.count),
                showHowTo: false,
                onSaved: recordIfComplete,
                onFinish: { index += 1 },
                onExit: onClose
            )
            .id(index)
        } else {
            WorkoutCompleteView(games: games, onDone: onClose)
        }
    }

    /// Writes today's workout once every game in the list has a workout round today.
    private func recordIfComplete(_ context: ModelContext) {
        let calendar = Calendar.current
        let today = (try? context.fetch(FetchDescriptor<GameResult>())) ?? []
        let done = Set(today.filter { $0.inWorkout && calendar.isDateInToday($0.playedAt) }.map(\.gameID))
        let alreadyRecorded = ((try? context.fetch(FetchDescriptor<WorkoutDay>())) ?? [])
            .contains { calendar.isDateInToday($0.day) }
        guard !alreadyRecorded, done.isSuperset(of: games.map(\.rawValue)) else { return }
        context.insert(WorkoutDay(day: .now, games: games.count))
        try? context.save()
    }
}
