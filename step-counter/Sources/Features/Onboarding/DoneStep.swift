import SwiftUI

struct DoneStep: View {
    @Environment(Profile.self) private var profile
    @State private var celebrate = false

    var body: some View {
        ZStack {
            Confetti(isActive: celebrate)
            VStack(spacing: Theme.Spacing.xl) {
                Spacer(minLength: Theme.Spacing.md)
                Mascot(pose: .trophy)
                StepTitle(title: "You're all set, \(profile.displayName)!",
                          detail: "Your goal is \(profile.stepGoal.formatted()) steps a day. Let's see how today goes.",
                          alignment: .center)
                Spacer(minLength: Theme.Spacing.md)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .onAppear { celebrate = true }
        .sensoryFeedback(.success, trigger: celebrate)
    }
}
