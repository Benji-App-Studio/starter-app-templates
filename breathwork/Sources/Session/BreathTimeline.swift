import Foundation

/// Pure timing maths: turns elapsed seconds into a `BreathFrame`.
struct BreathTimeline {
    let plan: SessionPlan

    func frame(at elapsed: Double) -> BreathFrame {
        var t = max(0, elapsed)
        var breathsBefore = 0
        for (index, segment) in plan.segments.enumerated() {
            if t < segment.seconds {
                return frame(in: segment, index: index, at: t, breathsBefore: breathsBefore)
            }
            t -= segment.seconds
            breathsBefore += segment.cycles
        }
        let last = plan.segments.last
        let phase = last?.exercise.phases.last ?? .exhale(1)
        return BreathFrame(segment: max(0, plan.segments.count - 1), breaths: breathsBefore,
                           phaseIndex: 0, phase: phase, progress: 1, phaseRemaining: 0, level: 0, finished: true)
    }

    private func frame(in segment: SessionSegment, index: Int, at t: Double, breathsBefore: Int) -> BreathFrame {
        let exercise = segment.exercise
        let cycle = Int(t / exercise.cycle)
        var within = t - Double(cycle) * exercise.cycle
        let levels = Self.levels(for: exercise.phases)
        for (i, phase) in exercise.phases.enumerated() {
            if within < phase.seconds || i == exercise.phases.count - 1 {
                let progress = min(1, within / phase.seconds)
                let eased = 0.5 - 0.5 * cos(Double.pi * progress)
                let level = levels[i].start + (levels[i].end - levels[i].start) * eased
                return BreathFrame(segment: index, breaths: breathsBefore + cycle, phaseIndex: i, phase: phase,
                                   progress: progress, phaseRemaining: Int(ceil(phase.seconds - within)),
                                   level: level, finished: false)
            }
            within -= phase.seconds
        }
        let last = exercise.phases[exercise.phases.count - 1]
        return BreathFrame(segment: index, breaths: breathsBefore + cycle, phaseIndex: exercise.phases.count - 1,
                           phase: last, progress: 1, phaseRemaining: 0, level: levels.last?.end ?? 0, finished: false)
    }

    /// Orb fullness at the start and end of each phase.
    static func levels(for phases: [BreathPhase]) -> [(start: Double, end: Double)] {
        var level = 0.0
        return phases.map { phase in
            let start = level
            switch phase.kind {
            case .inhale: level = phase.reach ?? 1
            case .exhale: level = phase.reach ?? 0
            case .hold, .rest: break
            }
            return (start, level)
        }
    }

    /// Time at which segment `index` starts.
    func start(ofSegment index: Int) -> Double {
        plan.segments.prefix(index).reduce(0) { $0 + $1.seconds }
    }
}
