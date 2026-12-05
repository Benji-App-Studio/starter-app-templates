import SwiftUI

/// "Tap on the dates of your last period": months of day circles, newest at the bottom. Tapping a
/// day starts a period of the usual length there; tapping a marked day clears it.
struct PeriodDatesStep: View {
    let title: String
    let months: Int
    @Binding var days: Set<Date>
    let primaryTitle: String
    let onPrimary: () -> Void
    let onNotSure: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.gutter)
            PeriodMonthsScroller(months: months, days: $days, periodLength: model.periodLength)
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: Theme.Spacing.sm) {
                PrimaryButton(title: "Not sure", fill: Theme.violetSoft, ink: Theme.violet, action: onNotSure)
                PrimaryButton(title: primaryTitle, isEnabled: !days.isEmpty, action: onPrimary)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.md)
            .background(Theme.background)
        }
    }
}
