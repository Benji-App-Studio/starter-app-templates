import SwiftUI

/// A vertical list of month grids ending with this month, scrolled to the bottom. Used by the
/// onboarding date steps and the "Edit period" sheet.
struct PeriodMonthsScroller: View {
    let months: Int
    @Binding var days: Set<Date>
    let periodLength: Int

    private var monthStarts: [Date] {
        (0..<months).reversed().map { DayKey.addMonths(-$0, to: .now) }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Array(DayKey.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
            Rectangle()
                .fill(Theme.hairline)
                .frame(height: Theme.Stroke.hairline)
                .accessibilityHidden(true)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: Theme.Spacing.lg) {
                        ForEach(monthStarts, id: \.self) { month in
                            PeriodMonthGrid(month: month, days: days) { day in
                                days = PeriodSelection.tap(day, in: days, periodLength: periodLength)
                            }
                            .id(month)
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.sm)
                    .padding(.bottom, Theme.Spacing.lg)
                }
                .onAppear { proxy.scrollTo(monthStarts.last, anchor: .bottom) }
            }
        }
        .sensoryFeedback(.selection, trigger: days)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
