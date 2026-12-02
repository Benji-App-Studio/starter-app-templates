import SwiftUI

struct ScheduleRow: View {
    let symbol: String
    let title: String
    let value: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Spacing.xl)
                .accessibilityHidden(true)
            // Title and value side by side, or the value under the title when large text needs the room.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    titleText
                    Spacer(minLength: Theme.Spacing.sm)
                    valueText
                        .multilineTextAlignment(.trailing)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    titleText
                    valueText
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }

    private var titleText: some View {
        Text(title)
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
    }

    private var valueText: some View {
        Text(value)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
    }
}
