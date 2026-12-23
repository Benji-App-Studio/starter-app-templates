import SwiftUI

/// The look of a section header whose whole row is a link.
struct SectionHeaderLabel: View {
    let title: String
    let action: String

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Side by side, or the action under the title at the accessibility text sizes.
    private var layout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
    }

    var body: some View {
        layout {
            Text(title)
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            if !typeSize.isAccessibilitySize { Spacer(minLength: Theme.Spacing.sm) }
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
