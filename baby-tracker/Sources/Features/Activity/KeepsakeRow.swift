import SwiftUI

/// A row for the things logged now and then: the drawing, the name with its latest entry, and a value.
struct KeepsakeRow: View {
    let kind: LogKind
    let title: String
    let detail: String
    var value: String?
    /// True when a tap logs something new instead of opening a page.
    var adds = false
    let action: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                KindBadge(kind: kind)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(Theme.Typeface.rowLabel)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(typeSize.isAccessibilitySize ? 4 : 2)
                    if typeSize.isAccessibilitySize { valueText }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: Theme.Spacing.xs)
                if !typeSize.isAccessibilitySize { valueText }
                Image(systemName: adds ? (model.canLog ? "plus" : "lock.fill") : "chevron.right")
                    .font(adds ? .callout.weight(.semibold) : .footnote.weight(.semibold))
                    .foregroundStyle(adds ? Theme.accent : Theme.muted)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(adds ? "Logs a new entry" : "")
    }

    @ViewBuilder
    private var valueText: some View {
        if let value {
            Text(value)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
        }
    }
}
