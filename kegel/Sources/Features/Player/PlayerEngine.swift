import Foundation
import Observation

/// Runs a routine second by second. A single task ticks once a second while the player is open;
/// pausing keeps the task alive but stops the clock.
@Observable
final class PlayerEngine {
    let routine: Routine
    private(set) var index = 0
    private(set) var remaining: Int
    private(set) var elapsed = 0
    private(set) var isPaused = false
    private(set) var isFinished = false
    private var loop: Task<Void, Never>?

    init(routine: Routine) {
        self.routine = routine
        remaining = routine.phases.first?.seconds ?? 0
    }

    var phase: Phase? {
        routine.phases.indices.contains(index) ? routine.phases[index] : nil
    }

    var nextPhase: Phase? {
        routine.phases.indices.contains(index + 1) ? routine.phases[index + 1] : nil
    }

    /// 0–1 through the current phase.
    var phaseProgress: Double {
        guard let phase, phase.seconds > 0 else { return 1 }
        return Double(phase.seconds - remaining) / Double(phase.seconds)
    }

    /// 0–1 through the whole routine.
    var totalProgress: Double {
        guard routine.totalSeconds > 0 else { return 1 }
        return min(1, Double(elapsed) / Double(routine.totalSeconds))
    }

    var hasStarted: Bool { elapsed > 0 || index > 0 }

    func start() {
        guard loop == nil, !isFinished else { return }
        loop = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self, !Task.isCancelled else { return }
                if self.isFinished { return }
                if !self.isPaused { self.tick() }
            }
        }
    }

    func togglePause() {
        isPaused.toggle()
    }

    func pause() {
        isPaused = true
    }

    /// Jumps to the next phase; on the last one, finishes.
    func skip() {
        guard !isFinished else { return }
        elapsed += remaining
        advance()
    }

    func stop() {
        loop?.cancel()
        loop = nil
    }

    private func tick() {
        elapsed += 1
        remaining -= 1
        if remaining <= 0 { advance() }
    }

    private func advance() {
        if index + 1 < routine.phases.count {
            index += 1
            remaining = routine.phases[index].seconds
        } else {
            remaining = 0
            isFinished = true
            stop()
        }
    }
}
