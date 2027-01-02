import Foundation
import Observation

/// Time of a routine: which pose, how long, and whether it rests.
@Observable
final class RoutineClock {
    enum Stage: Equatable { case ready, pose(Int), done }

    let steps: [Routine.Step]
    private(set) var stage = Stage.ready
    private(set) var isRunning = false
    /// Seconds in the poses that are over.
    private var spent = 0.0
    private var before = 0.0
    private var since: Date?

    init(_ steps: [Routine.Step]) { self.steps = steps }

    var index: Int? { if case .pose(let index) = stage { index } else { nil } }

    /// Seconds in this pose.
    func elapsed(_ now: Date = .now) -> Double { before + (since.map { max(0, now.timeIntervalSince($0)) } ?? 0) }

    /// At least half of it was done. Who only skips through has not done it.
    var counts: Bool { spent >= Double(steps.map(\.seconds).reduce(0, +)) / 2 }

    func start() { go(to: 0) }

    func go(to index: Int) {
        guard index >= 0 else { return }
        spent += min(elapsed(), self.index.map { Double(steps[$0].seconds) } ?? 0)
        before = 0
        guard index < steps.count else {
            stage = .done
            isRunning = false
            since = nil
            return
        }
        stage = .pose(index)
        isRunning = true
        since = .now
    }

    func toggle() { isRunning ? rest() : goOn() }

    func rest() {
        guard isRunning else { return }
        before = elapsed()
        since = nil
        isRunning = false
    }

    private func goOn() {
        guard index != nil else { return }
        since = .now
        isRunning = true
    }

    /// Goes to the next pose when this one is over.
    func look() {
        if let index, isRunning, elapsed() >= Double(steps[index].seconds) { go(to: index + 1) }
    }
}
