import SwiftUI

/// One quiet line under the trial switch: "Due today $0.00" and how many days are free.
struct DueTodayRow: View {
    let days: Int
    let currencyCode: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                dueToday
                Spacer(minLength: Theme.Spacing.sm)
                free
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                dueToday
                free
            }
        }
        .font(Theme.Typeface.subheadline)
        .padding(.horizontal, Theme.Spacing.xxs)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var dueToday: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Text("Due today")
                .foregroundStyle(Theme.secondary)
            Text(Decimal.zero.formatted(.currency(code: currencyCode)))
                .fontWeight(.semibold)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
        }
    }

    private var free: some View {
        Label("\(days) days free", systemImage: "gift")
            .fontWeight(.semibold)
            .foregroundStyle(Theme.ink)
    }
}
