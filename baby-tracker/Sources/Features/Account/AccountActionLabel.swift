import SwiftUI

/// An action line in an account list ("Add child", "Subscribe", "Restore purchases"): SF medium, no chevron.
struct AccountActionLabel: View {
    let title: String
    var role: ButtonRole?

    var body: some View {
        Text(title)
            .font(Theme.Typeface.body.weight(.medium))
            .foregroundStyle(role == .destructive ? Theme.destructive : Theme.accent)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.row, alignment: .leading)
            .padding(.horizontal, Theme.Spacing.lg)
            .contentShape(.rect)
    }
}
