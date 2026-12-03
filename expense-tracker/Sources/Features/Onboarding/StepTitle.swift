import SwiftUI

/// The italic serif question at the top of a step.
struct StepTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.Typeface.question)
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Theme.Spacing.xl)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
            .accessibilityAddTraits(.isHeader)
    }
}
