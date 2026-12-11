import SwiftUI

/// A section title on the tabs, with an optional trailing action.
struct SectionHeader: View {
    let title: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Theme.Spacing.xs)
            if let actionTitle, let action {
                LinkButton(title: actionTitle, color: Theme.accent, action: action)
            }
        }
    }
}
