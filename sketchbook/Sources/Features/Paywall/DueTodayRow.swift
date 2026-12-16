import SwiftUI

/// "Due today $0.00" and "7 days free" above the plans while the trial applies.
struct DueTodayRow: View {
    let days: Int
    let currencyCode: String

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Due today")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text(Decimal.zero.formatted(.currency(code: currencyCode)))
                    .font(Theme.Typeface.headline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
            }
            Spacer()
            Label("\(days) days free", systemImage: "gift")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.accent.opacity(0.16), in: .rect(cornerRadius: Theme.Radius.control))
        .accessibilityElement(children: .combine)
    }
}
