import SwiftUI

/// One exercise: length, benefits, the steps, Start.
struct BreathingDetail: View {
    let exercise: BreathingExercise
    let onBack: () -> Void
    let onStart: () -> Void

    var body: some View {
        FlowPage(title: exercise.title, accent: exercise.tint, onLeading: onBack, buttonTitle: "Start", onContinue: onStart) {
            Label("\(exercise.totalSeconds / 60) minutes · \(exercise.breaths) breaths", systemImage: "clock")
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(Theme.secondary)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                FlowQuestion(text: "Benefits")
                Text(exercise.benefits)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                FlowQuestion(text: "Breathing technique")
                ForEach(Array(exercise.pattern.enumerated()), id: \.offset) { index, phase in
                    HStack(spacing: Theme.Spacing.sm) {
                        Text("\(index + 1)")
                            .font(Theme.Typeface.small)
                            .foregroundStyle(Theme.onAccent)
                            .frame(width: Theme.Size.badge, height: Theme.Size.badge)
                            .background(exercise.tint, in: .circle)
                            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        Text("\(phase.instruction) for \(phase.seconds) seconds")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                    }
                }
            }
        }
    }
}
