import SwiftUI

/// "Today" and what that day added up to.
struct DayHeader: View {
    let title: String
    let minutes: Int

    var body: some View {
        HStack {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Spacer(minLength: Theme.Spacing.md)
            Text(TimeFormat.minutes(minutes))
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
        }
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.xxs)
        .listRowInsets(EdgeInsets(top: 0, leading: Theme.Spacing.gutter, bottom: 0, trailing: Theme.Spacing.gutter))
        .background(Theme.background)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
