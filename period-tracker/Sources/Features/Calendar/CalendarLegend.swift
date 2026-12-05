import SwiftUI

/// What the marks on the calendar mean.
struct CalendarLegend: View {
    let showsFertility: Bool

    var body: some View {
        FlowLayout {
            item("Period") { Circle().fill(Theme.Phase.period) }
            item("Predicted") {
                Circle().strokeBorder(Theme.Phase.period, style: StrokeStyle(lineWidth: 1.5, dash: [2, 2]))
            }
            if showsFertility {
                item("Fertile") { Circle().fill(Theme.Phase.fertileSoft) }
                item("Ovulation") { Circle().strokeBorder(Theme.Phase.ovulation, lineWidth: 2) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func item(_ title: String, @ViewBuilder mark: () -> some View) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            mark().frame(width: 12, height: 12)
            Text(title)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
        }
        .padding(.trailing, Theme.Spacing.xs)
    }
}
