import SwiftUI

/// One row of the Me menu: icon, title, an optional value and a chevron.
struct MenuRow: View {
    let title: String
    let symbol: String
    var value: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.icon)
                    .accessibilityHidden(true)
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let value {
                    Text(value).font(Theme.Typeface.callout).foregroundStyle(Theme.accent)
                }
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.primaryButton)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
