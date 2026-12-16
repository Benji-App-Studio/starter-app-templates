import SwiftUI

/// Confetti falls only through the space around Pip, so it never crosses the title or the line under it.
struct DoneStep: View {
    @Environment(Profile.self) private var profile
    @State private var celebrate = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Mascot(pose: .trophy)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .background { Confetti(isActive: celebrate) }
                .clipped()
            StepTitle(title: "You're all set, \(profile.displayName)!",
                      detail: "Your goal is \(profile.stepGoal.formatted()) steps a day. Let's see how today goes.",
                      alignment: .center)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
        }
        .onAppear { celebrate = true }
        .sensoryFeedback(.success, trigger: celebrate)
    }
}
