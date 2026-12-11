import SwiftUI

/// The written steps and benefits of one move.
struct ExerciseInfoSheet: View {
    let exercise: Exercise
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                SheetHeader(title: exercise.name) { dismiss() }
                list("Steps", exercise.steps, color: Theme.accent)
                list("Benefits", exercise.benefits, color: Theme.sage)
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func list(_ title: String, _ lines: [String], color: Color) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title).font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
            ForEach(lines, id: \.self) { line in
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    Circle().fill(color.opacity(0.5)).frame(width: 10, height: 10)
                    Text(line)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}
