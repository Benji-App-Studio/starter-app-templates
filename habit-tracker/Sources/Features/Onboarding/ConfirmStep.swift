import SwiftUI

/// One of the three yes-steps: a character and a question the big button answers.
struct ConfirmStep: View {
    let title: String
    let image: String

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.illustration, height: Theme.Size.illustration)
                .accessibilityHidden(true)
            StepText(title: title)
            Spacer()
        }
    }
}
