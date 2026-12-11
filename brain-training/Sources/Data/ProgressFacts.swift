import Foundation

/// Numbers worked out from the saved records: bests, streaks, skill scores. Views and the
/// achievement check read the same figures.
struct ProgressFacts {
    let results: [GameResult]
    let workouts: [WorkoutDay]
    let tests: [TestResult]

    func best(_ game: GameKind) -> Int {
        results.filter { $0.gameID == game.rawValue }.map(\.score).max() ?? 0
    }

    func latest(_ game: GameKind) -> GameResult? {
        results.filter { $0.gameID == game.rawValue }.max { $0.playedAt < $1.playedAt }
    }

    func plays(_ game: GameKind) -> Int {
        results.count { $0.gameID == game.rawValue }
    }

    /// 0...100: how far the best score is towards Diamond.
    func skillScore(_ category: SkillCategory) -> Int {
        let games = GameKind.allCases.filter { $0.category == category }
        let values = games.map { game -> Double in
            let diamond = Double(ScoreStage.diamond.threshold(for: game))
            return min(1, Double(best(game)) / diamond)
        }
        guard !values.isEmpty else { return 0 }
        return Int((values.reduce(0, +) / Double(values.count) * 100).rounded())
    }

    /// Days in a row with a finished workout, ending today or yesterday.
    func streak(today: Date = .now, calendar: Calendar = .current) -> Int {
        let days = Set(workouts.map { calendar.startOfDay(for: $0.day) })
        var cursor = calendar.startOfDay(for: today)
        if !days.contains(cursor) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: cursor), days.contains(yesterday) else {
                return 0
            }
            cursor = yesterday
        }
        var count = 0
        while days.contains(cursor) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return count
    }

    func workoutDone(on date: Date = .now, calendar: Calendar = .current) -> Bool {
        workouts.contains { calendar.isDate($0.day, inSameDayAs: date) }
    }

    /// Achievements the records earn, whether or not they are saved as unlocked yet.
    var earned: Set<Achievement> {
        var set: Set<Achievement> = []
        if results.count >= 1 { set.insert(.firstGame) }
        if results.count >= 10 { set.insert(.tenGames) }
        if results.count >= 50 { set.insert(.fiftyGames) }
        if !workouts.isEmpty { set.insert(.firstWorkout) }
        let longest = longestStreak
        if longest >= 3 { set.insert(.streakThree) }
        if longest >= 7 { set.insert(.streakSeven) }
        if results.contains(where: { $0.score >= 1000 }) { set.insert(.bigScore) }
        if results.contains(where: { $0.correct >= 10 && $0.incorrect == 0 }) { set.insert(.perfectRound) }
        if Set(results.map(\.gameID)).isSuperset(of: GameKind.allCases.map(\.rawValue)) { set.insert(.allGames) }
        if !tests.isEmpty { set.insert(.firstTest) }
        if Set(tests.map(\.testID)).isSuperset(of: TestLibrary.all.map(\.id)) { set.insert(.allTests) }
        if results.contains(where: { $0.level >= 8 }) { set.insert(.levelEight) }
        return set
    }

    /// The longest run of consecutive workout days ever.
    var longestStreak: Int {
        let calendar = Calendar.current
        let days = Set(workouts.map { calendar.startOfDay(for: $0.day) }).sorted()
        var longest = 0
        var run = 0
        var previous: Date?
        for day in days {
            if let previous, calendar.date(byAdding: .day, value: 1, to: previous) == day {
                run += 1
            } else {
                run = 1
            }
            longest = max(longest, run)
            previous = day
        }
        return longest
    }
}
