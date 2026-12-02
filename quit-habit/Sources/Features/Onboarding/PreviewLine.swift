import SwiftUI

/// One line of what the person will keep. Shows a quiet dash until its question is answered. At
/// accessibility text sizes the value moves under the title instead of shrinking it.
struct PreviewLine: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let symbol: String
    let title: String
    let value: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(.footnote)
                .foregroundStyle(value == nil ? Theme.muted : Theme.accent)
                .frame(width: Theme.Size.symbol)
                .contentTransition(.symbolEffect(.replace))
                .accessibilityHidden(true)
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs))
            layout {
                Text(title)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(Theme.Scale.label)
                    .contentTransition(.opacity)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(value ?? "–")
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(value == nil ? Theme.muted : Theme.ink)
                    .monospacedDigit()
                    .lineLimit(1)
                    .contentTransition(reduceMotion ? .opacity : .numericText())
                    .accessibilityLabel(value ?? "Not answered yet")
            }
        }
        .accessibilityElement(children: .combine)
    }
}
