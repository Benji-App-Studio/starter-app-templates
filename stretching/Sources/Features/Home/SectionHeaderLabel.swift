import SwiftUI

/// The look of a section header whose whole row is a link.
struct SectionHeaderLabel: View {
    let title: String
    let action: String

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: Theme.Spacing.sm)
            HStack(spacing: Theme.Spacing.xxs) {
                Text(action)
                Image(systemName: "chevron.right").font(.caption.weight(.bold))
            }
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(Theme.accent)
        }
        .frame(minHeight: Theme.Size.tapTarget)
        .contentShape(.rect)
    }
}
