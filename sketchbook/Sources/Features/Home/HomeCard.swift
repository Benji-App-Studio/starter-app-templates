import SwiftUI

/// The card under the shelf: a symbol, two lines and one action.
struct HomeCard: View {
    let symbol: String
    let eyebrow: String
    let title: String
    let actionTitle: String
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Large text stacks the button under the words so neither is squeezed.
    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }

    var body: some View {
        layout {
            Image(systemName: symbol)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 44, height: 44)
                .background(Theme.accent.opacity(0.16), in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(eyebrow)
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !dynamicTypeSize.isAccessibilitySize { Spacer(minLength: 0) }
            Button(action: action) {
                Text(actionTitle)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .fixedSize()
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tap)
                    .background(Theme.accent, in: .capsule)
            }
            .buttonStyle(PressStyle())
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .contain)
    }
}
