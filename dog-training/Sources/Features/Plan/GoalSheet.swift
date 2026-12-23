import SwiftUI

/// "Today's goal completed!", shown when the day's steps reach the goal.
struct GoalSheet: View {
    let dogName: String
    let goal: Int

    @Environment(\.dismiss) private var dismiss
    @State private var shown = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Mascot(pose: .trophy, size: Theme.Size.stepArt)
            VStack(spacing: Theme.Spacing.xs) {
                Text("Today's goal completed!")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("\(goal) \(goal == 1 ? "step" : "steps") done. \(dogName) earned a long sniffy walk and a nap.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            PrimaryButton(title: "Great!") { dismiss() }
        }
        .padding(Theme.Spacing.gutter)
        .presentationDetents([.medium])
        .presentationBackground(Theme.background)
        .sensoryFeedback(.success, trigger: shown)
        .onAppear { shown = true }
    }
}
