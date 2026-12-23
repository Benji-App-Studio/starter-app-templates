import SwiftData
import SwiftUI

/// "Find the right muscle": try one squeeze and tick what you notice. All four ticked means you
/// found it.
struct MuscleTestView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var checked: Set<Int> = []

    private let checks = [
        "I feel a lift between my legs",
        "My buttocks stay relaxed",
        "My thighs and belly stay relaxed",
        "I keep breathing while I squeeze",
    ]

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: PlanStep.muscleTest.title) { dismiss() }
            StepScaffold(buttonTitle: "I found it", isEnabled: checked.count == checks.count, onButton: finish) {
                ArtPlate(name: "artPelvis", height: Theme.Size.stepArt)
                StepHeader(title: "Try one gentle squeeze",
                           subtitle: "Sit or lie down, squeeze for three seconds, then let go. Tick each one you notice.")
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(Array(checks.enumerated()), id: \.offset) { index, text in
                        ChoiceRow(option: OnboardingOption(id: "\(index)", label: text),
                                  isSelected: checked.contains(index), showsCheck: true) {
                            if checked.contains(index) { checked.remove(index) } else { checked.insert(index) }
                        }
                    }
                }
                InfoNote(text: "If you feel pain, or can't feel anything after a few tries, a pelvic health physiotherapist can help you find the muscle.")
            }
        }
        .background(Theme.background)
        .sensoryFeedback(.selection, trigger: checked)
    }

    private func finish() {
        StepMarker.mark(.muscleTest, in: context)
        dismiss()
    }
}
