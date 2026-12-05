import SwiftUI

struct HabitsIntroStep: View {
    let next: () -> Void

    var body: some View {
        OnboardingPage(title: "A few quick questions about your memory habits",
                       message: "Three yes-or-no questions. There are no wrong answers.") {
            Image("art-cap")
                .resizable()
                .scaledToFit()
                .frame(width: 140, height: 140)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
        } content: {
            EmptyView()
        } footer: {
            PrimaryButton(title: "Let's go", action: next)
        }
    }
}
