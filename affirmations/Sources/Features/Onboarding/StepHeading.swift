import SwiftUI

/// The centered serif question and its one-line explanation, shared by every onboarding step.
struct StepHeading: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .lineSpacing(2)
                .accessibilityAddTraits(.isHeader)
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(Theme.Typeface.subtitle)
                    .foregroundStyle(Theme.secondary)
                    .lineSpacing(4)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }
}
