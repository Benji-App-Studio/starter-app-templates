import SwiftUI

/// A row in a settings well: a title, an optional value, and a trailing mark.
struct SettingsLink: View {
    let title: String
    var value: String?
    var symbol: String? = "chevron.right"
    var tint: Color = Theme.ink
    var action: (() -> Void)?

    var body: some View {
        if let action {
            Button(action: action) { row }
                .buttonStyle(PressStyle())
        } else {
            row
        }
    }

    private var row: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(tint)
            Spacer(minLength: Theme.Spacing.xs)
            if let value {
                Text(value)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.inkSoft)
            }
            if action != nil, let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.inkSoft)
                    .accessibilityHidden(true)
            }
        }
        .frame(minHeight: Theme.Size.hit)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
