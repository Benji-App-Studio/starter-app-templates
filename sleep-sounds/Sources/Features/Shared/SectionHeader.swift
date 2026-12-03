import SwiftUI

/// A section title with an optional trailing action, e.g. "Made for tonight · See all".
struct SectionHeader: View {
    let title: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(Theme.Typeface.cardTitle)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Theme.Spacing.xs)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                    .buttonStyle(PressStyle())
            }
        }
    }
}
