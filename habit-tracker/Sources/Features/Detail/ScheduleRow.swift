import SwiftUI

struct ScheduleRow: View {
    let symbol: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Spacing.xl)
                .accessibilityHidden(true)
            Text(title)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
            Spacer(minLength: Theme.Spacing.sm)
            Text(value)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }
}
