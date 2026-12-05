import SwiftUI

/// "December 2026" with the year in the app color. Tapping it opens the month; "Today" jumps back.
struct PlanHeader: View {
    let day: Date
    let monthOpen: Bool
    let onToggleMonth: () -> Void
    let onToday: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Button(action: onToggleMonth) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    HighlightTitle(before: day.formatted(.dateTime.month(.wide)) + " ",
                                   highlight: day.formatted(.dateTime.year()),
                                   font: Theme.Typeface.title)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.muted)
                        .rotationEffect(.degrees(monthOpen ? 180 : 0))
                }
                .frame(minHeight: Theme.Size.target)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("\(day.formatted(.dateTime.month(.wide).year())), \(monthOpen ? "hide" : "show") month")
            Spacer()
            if PlanDay.start(day) != PlanDay.today {
                Button(action: onToday) {
                    Text("Today")
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(minHeight: 32)
                        .background(Theme.sunk, in: .capsule)
                        .frame(minHeight: Theme.Size.target)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .transition(.opacity)
            }
        }
        // The header is a label, not reading text: past the first accessibility size it stops growing.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .animation(Motion.quick, value: monthOpen)
    }
}
