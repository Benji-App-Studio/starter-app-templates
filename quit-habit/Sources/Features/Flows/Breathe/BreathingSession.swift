import SwiftUI

/// The guided session: a circle that grows and shrinks with each phase, the instruction and
/// the time left. With Reduce Motion the circle stays still and only the words change.
struct BreathingSession: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let exercise: BreathingExercise
    let onStop: () -> Void
    let onFinish: () -> Void
    @State private var remaining: Int
    @State private var phaseIndex = 0
    @State private var scale = Theme.Breath.restingScale

    init(exercise: BreathingExercise, onStop: @escaping () -> Void, onFinish: @escaping () -> Void) {
        self.exercise = exercise
        self.onStop = onStop
        self.onFinish = onFinish
        _remaining = State(initialValue: exercise.totalSeconds)
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            FlowHeader(leading: .cancel, onLeading: onStop)
            Spacer(minLength: 0)
            Text(Duration.seconds(remaining), format: .time(pattern: .minuteSecond))
                .font(Theme.Typeface.numeral)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
            ZStack {
                Circle()
                    .fill(exercise.tint.opacity(0.18))
                    .scaleEffect(reduceMotion ? 1 : min(1, scale + 0.15))
                Circle()
                    .fill(exercise.tint)
                    .scaleEffect(reduceMotion ? Theme.Breath.restingScale : scale)
            }
            .frame(width: Theme.Size.breathMax, height: Theme.Size.breathMax)
            .accessibilityHidden(true)
            Text(phase.instruction)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
                .accessibilityAddTraits(.updatesFrequently)
            Spacer(minLength: 0)
        }
        .padding(.bottom, Theme.Spacing.xl)
        .background(Theme.background)
        .sensoryFeedback(.impact(weight: .light), trigger: phaseIndex)
        .task { await run() }
    }

    private var phase: BreathPhase { exercise.pattern[phaseIndex % exercise.pattern.count] }

    private func run() async {
        var index = 0
        while remaining > 0 {
            phaseIndex = index
            let current = exercise.pattern[index % exercise.pattern.count]
            withAnimation(reduceMotion ? nil : Motion.breath(seconds: current.seconds)) {
                scale = current.endScale(from: scale, resting: Theme.Breath.restingScale)
            }
            for _ in 0..<current.seconds where remaining > 0 {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled { return }
                remaining -= 1
            }
            index += 1
        }
        onFinish()
    }
}
