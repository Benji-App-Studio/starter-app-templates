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

    /// Today's workout. Once you have trained today it stays the one you did, so the card never
    /// calls tomorrow's workout done.
    var todaysWorkout: Workout {
        let today = sessions.filter { Calendar.current.isDateInToday($0.startedAt) }
        if let last = today.max(by: { $0.startedAt < $1.startedAt }), let done = Workout.with(id: last.workoutID, own: own), isUnlocked(done) {
            return done
        }
        return model.entitled ? plan.workout(after: planSessionsDone) : .classic
    }

    var isWorkoutDay: Bool {
        model.workoutDays.contains(Calendar.current.component(.weekday, from: .now))
    }

    var doneToday: Bool {
        sessions.contains { Calendar.current.isDateInToday($0.startedAt) }
    }

    func isUnlocked(_ workout: Workout) -> Bool {
        workout.isFree || model.entitled
    }

    var streak: Streak {
        Streak.compute(workoutDates: sessions.map(\.startedAt), workoutDays: model.workoutDays)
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
