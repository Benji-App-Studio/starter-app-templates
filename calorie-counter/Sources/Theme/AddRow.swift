import SwiftUI

/// A row that adds something: a dashed plus square, what it adds, and a quiet detail on the right.
/// Used where a list is still empty, so the empty slot itself is the action.
struct AddRow: View {
    let title: String
    var detail: String?
    var accessibilityValue = ""
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "plus")
                    .font(Theme.Typeface.caption.weight(.heavy))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.addSquare, height: Theme.Size.addSquare)
                    .overlay {
                        Rectangle()
                            .strokeBorder(Theme.ink, style: Theme.Rule.dashed)
                    }
                Text(title)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                Spacer(minLength: Theme.Spacing.sm)
                if let detail {
                    Text(detail)
                        .font(Theme.Typeface.gramsSmall)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget, alignment: .leading)
            .padding(.vertical, Theme.Spacing.xs)
            .contentShape(.rect)
            .overlay(alignment: .bottom) {
                LabelRule(color: Theme.hairline)
            }
        }
        .buttonStyle(RowPressStyle())
        .accessibilityLabel(title)
        .accessibilityValue(accessibilityValue)
    }
}
