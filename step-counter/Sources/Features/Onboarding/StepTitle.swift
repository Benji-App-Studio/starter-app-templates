import SwiftUI

/// Title and supporting line at the top of an onboarding page.
struct StepTitle: View {
    let title: String
    let detail: String
    var alignment: HorizontalAlignment = .leading

    var body: some View {
        VStack(alignment: alignment, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text(detail)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
        }
        .multilineTextAlignment(alignment == .center ? .center : .leading)
        .frame(maxWidth: .infinity, alignment: alignment == .center ? .center : .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}
