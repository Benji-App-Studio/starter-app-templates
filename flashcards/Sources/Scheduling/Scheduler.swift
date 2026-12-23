import Foundation

/// SM-2 spaced repetition as a pure function. The date is passed in, so the whole schedule can be
/// tested without waiting (see `scripts/test-scheduler.sh`).
nonisolated enum Scheduler {
    static let masteredDays: Double = 21

    static func review(_ state: ReviewState, grade: Grade, algorithm: Algorithm, now: Date) -> ReviewState {
        let params = SchedulerParams.for(algorithm)
        var next = state
        switch grade {
        case .gotIt:
            next.reps += 1
            switch next.reps {
            case 1: next.intervalDays = params.firstInterval
            case 2: next.intervalDays = params.secondInterval
            default:
                let grown = max(state.intervalDays, params.secondInterval) * state.ease * params.intervalModifier
                next.intervalDays = max(grown, state.intervalDays + 1)
            }
            next.intervalDays = min(next.intervalDays, params.maxInterval)
            next.due = now.addingTimeInterval(next.intervalDays * 86_400)
        case .notQuite:
            next.reps = 0
            next.lapses += 1
            next.ease = max(SchedulerParams.minEase, state.ease - params.lapsePenalty)
            next.intervalDays = params.relearnMinutes / 1_440
            next.due = now.addingTimeInterval(params.relearnMinutes * 60)
        }
        return next
    }

    /// The gap the card would get, for the label under each answer button.
    static func preview(_ state: ReviewState, grade: Grade, algorithm: Algorithm, now: Date) -> TimeInterval {
        let next = review(state, grade: grade, algorithm: algorithm, now: now)
        return (next.due ?? now).timeIntervalSince(now)
    }

    /// "10m", "6d", "3mo".
    static func shortLabel(_ seconds: TimeInterval) -> String {
        let minutes = seconds / 60
        if minutes < 60 { return "\(max(1, Int(minutes.rounded())))m" }
        let hours = minutes / 60
        if hours < 24 { return "\(Int(hours.rounded()))h" }
        let days = hours / 24
        if days < 30 { return "\(Int(days.rounded()))d" }
        if days < 365 { return "\(Int((days / 30).rounded()))mo" }
        return "\(Int((days / 365).rounded()))y"
    }

    /// Gaps a card gets if every answer is "Got it", for the onboarding curve.
    static func perfectRun(_ algorithm: Algorithm, reviews: Int) -> [Double] {
        var state = ReviewState.new(for: algorithm)
        var now = Date(timeIntervalSince1970: 0)
        var gaps: [Double] = []
        for _ in 0..<reviews {
            state = review(state, grade: .gotIt, algorithm: algorithm, now: now)
            gaps.append(state.intervalDays)
            now = state.due ?? now
        }
        return gaps
    }
}
