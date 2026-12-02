import SwiftUI

/// The serif title and its one-line explanation at the top of a step.
struct StepTitle: View {
    let title: String
    let detail: String
    var font = Theme.Typeface.question

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(font)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(detail)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
