import Foundation

/// Works out what to train from the answers, the subscription and the history.
/// Without Pro, Today is always the free Classic Seven; with Pro it follows the plan's rotation.
struct Trainer {
    let model: AppModel
    let sessions: [WorkoutSession]
    var own: [OwnWorkout] = []

    var plan: WorkoutPlan { model.goal.plan }

    /// Workout days done since the plan started. A second workout on one day does not move the
    /// plan on, because the plan has one workout for each day.
    var planSessionsDone: Int {
        let calendar = Calendar.current
        return Set(sessions.filter { $0.startedAt >= model.planStart }.map { calendar.startOfDay(for: $0.startedAt) }).count
    }

    var planSessionsTotal: Int { plan.totalSessions(daysPerWeek: model.workoutDays.count) }

    var planProgress: Double {
        min(1, Double(planSessionsDone) / Double(max(1, planSessionsTotal)))
    }

    private var sessionsToday: [WorkoutSession] {
        sessions.filter { Calendar.current.isDate($0.startedAt, inSameDayAs: model.today) }
    }

    /// Today's workout. Once you have trained today it stays the one you did, so the card never
    /// calls tomorrow's workout done.
    var todaysWorkout: Workout {
        if let last = sessionsToday.max(by: { $0.startedAt < $1.startedAt }), let done = Workout.with(id: last.workoutID, own: own), isUnlocked(done) {
            return done
        }
        // The one you did can be gone, when it was your own and you deleted it. Today still counts
        // as done, so the plan's workout for today is the one before the next.
        return model.entitled ? plan.workout(after: max(0, planSessionsDone - (doneToday ? 1 : 0))) : .classic
    }

    var isWorkoutDay: Bool {
        model.workoutDays.contains(Calendar.current.component(.weekday, from: model.today))
    }

    var doneToday: Bool {
        !sessionsToday.isEmpty
    }

    func isUnlocked(_ workout: Workout) -> Bool {
        workout.isFree || model.entitled
    }

    var streak: Streak {
        Streak.compute(workoutDates: sessions.map(\.startedAt), workoutDays: model.workoutDays, now: model.today)
    }

    func launch(_ workout: Workout, rounds: Int) -> WorkoutLaunch {
        WorkoutLaunch(
            workout: workout,
            moves: workout.moves(for: model.limitations),
            rounds: rounds,
            timing: model.timing,
            partner: model.partner
        )
    }
}
