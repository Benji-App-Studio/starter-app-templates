import SwiftUI

struct HelpStep: View {
    let next: () -> Void

    var body: some View {
        OnboardingPage(title: "Here to help you remember",
                       message: "Textbooks, lectures, a word you heard today: turn anything into cards and review them at the right moments.") {
            Image("art-help")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .frame(height: 220)
                .accessibilityHidden(true)
        } content: {
            EmptyView()
        } footer: {
            PrimaryButton(title: "Continue", action: next)
        }
    }
}
