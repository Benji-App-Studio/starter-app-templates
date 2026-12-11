import SwiftUI

/// A section title with an optional trailing action, like "New classes   All new >".
struct SectionHeader: View {
    let title: String
    var action: String?
    var onAction: () -> Void = {}

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Theme.Spacing.sm)
            if let action {
                Button(action: onAction) {
                    HStack(spacing: Theme.Spacing.xxs) {
                        Text(action)
                        Image(systemName: "chevron.right").font(.caption.weight(.bold))
                    }
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
        }
    }
}
