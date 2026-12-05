import Foundation

/// Where a joined challenge stands today.
struct ChallengeProgress {
    let challenge: Challenge
    let startDay: Date
    /// Steps on each day of the challenge so far.
    let daySteps: [Int]
    let state: ChallengeState
    /// Days counted so far, today included.
    let elapsedDays: Int

    init(run: ChallengeRun, challenge: Challenge, index: ActivityIndex, today: Date = .now) {
        self.challenge = challenge
        startDay = run.startDay
        let todayStart = DateMath.startOfDay(today)
        let elapsed = (Calendar.current.dateComponents([.day], from: run.startDay, to: todayStart).day ?? 0) + 1
        elapsedDays = min(max(elapsed, 0), challenge.days)
        daySteps = (0..<elapsedDays).map { index.steps(on: DateMath.addDays($0, to: run.startDay)) }
        let finished = elapsed > challenge.days
        switch challenge.rule {
        case .everyDay(let target):
            let pastDays = finished ? daySteps : Array(daySteps.dropLast())
            if pastDays.contains(where: { $0 < target }) {
                state = .missed
            } else if daySteps.count == challenge.days && daySteps.allSatisfy({ $0 >= target }) {
                state = .won
            } else {
                state = .active
            }
        case .total(let target):
            if daySteps.reduce(0, +) >= target {
                state = .won
            } else {
                state = finished ? .missed : .active
            }
        }
    }

    var total: Int { daySteps.reduce(0, +) }

    var fraction: Double {
        switch challenge.rule {
        case .everyDay(let target):
            Double(daySteps.filter { $0 >= target }.count) / Double(challenge.days)
        case .total(let target):
            min(1, Double(total) / Double(target))
        }
    }

    var daysLeft: Int { max(0, challenge.days - elapsedDays) }

    var summary: String {
        switch challenge.rule {
        case .everyDay(let target):
            "\(daySteps.filter { $0 >= target }.count) of \(challenge.days) days done"
        case .total(let target):
            "\(total.formatted()) of \(target.formatted()) steps"
        }
    }
}
