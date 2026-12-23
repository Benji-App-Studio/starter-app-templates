import Foundation

/// Works out what to train from the answers, the subscription and the history.
/// Without Pro, Today is always the free Classic Seven; with Pro it follows the plan's rotation.
struct Trainer {
    let model: AppModel
    let sessions: [WorkoutSession]

    var plan: WorkoutPlan { model.goal.plan }

    /// Sessions done since the plan started.
    var planSessionsDone: Int {
        sessions.filter { $0.startedAt >= model.planStart }.count
    }

    var planSessionsTotal: Int { plan.totalSessions(daysPerWeek: model.workoutDays.count) }

    var planProgress: Double {
        min(1, Double(planSessionsDone) / Double(max(1, planSessionsTotal)))
    }

    var todaysWorkout: Workout {
        model.entitled ? plan.workout(after: planSessionsDone) : .classic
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
