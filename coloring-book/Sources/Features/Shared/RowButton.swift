import SwiftUI

/// A full-width row in a grouped sheet: a title, an optional value, and a trailing symbol.
struct RowButton: View {
    let title: String
    var value: String?
    var systemImage = "chevron.right"
    var tone = Theme.ink
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(tone)
                Spacer(minLength: Theme.Spacing.sm)
                if let value {
                    Text(value)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                }
                Image(systemName: systemImage)
                    .font(.system(.body, weight: .medium))
                    .foregroundStyle(tone == Theme.ink ? Theme.secondary : tone)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.primaryButton)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
