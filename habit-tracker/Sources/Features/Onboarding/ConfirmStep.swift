import SwiftUI

/// One of the three yes-steps: the question on top and a large character under it, which the big
/// button answers.
struct ConfirmStep: View {
    let title: String
    let image: String

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            StepText(title: title)
                .padding(.top, Theme.Spacing.xxl)
            Spacer(minLength: 0)
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: Theme.Size.illustrationLarge, maxHeight: Theme.Size.illustrationLarge)
                .accessibilityHidden(true)
            Spacer(minLength: 0)
            Spacer(minLength: 0)
        }
    }
}
