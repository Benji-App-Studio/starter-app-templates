import SwiftUI

/// A section title with an optional trailing action, like "New classes   All new >".
struct SectionHeader: View {
    let title: String
    var action: String?
    var onAction: () -> Void = {}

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
