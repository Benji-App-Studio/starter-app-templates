import SwiftUI

/// The first page lets the person do the core thing at once: drag the face, and the page takes on
/// the mood.
struct WelcomePrompt: View {
    let step: OnboardingStep
    @Binding var progress: Double
    let mood: Mood?
    let onCommit: (Mood) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            OnboardingTitle(title: step.title, detail: step.body)
            VStack(spacing: Theme.Spacing.xs) {
                MoodDial(progress: $progress, valueLabel: mood == nil ? "Not chosen yet" : nil, onCommit: onCommit)
                MoodReadout(
                    mood: mood,
                    hint: mood == nil ? "Tap a mood on the arc, or drag the face" : "The whole page takes on your mood"
                )
            }
        }
    }
}
