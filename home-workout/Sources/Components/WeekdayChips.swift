import SwiftUI

/// Seven capsule chips, Monday first where the calendar says so, wrapping four and three on a
/// phone. Chosen days fill with the accent; the rest sit on a pale wash. At least one stays on.
struct WeekdayChips: View {
    @Binding var days: Set<Int>
    /// Four chips and three gaps fill a row, so seven fall into four and three.
    @State private var chipWidth: CGFloat = 76

    private var ordered: [Int] {
        let first = Calendar.current.firstWeekday
        return (0..<7).map { (first - 1 + $0) % 7 + 1 }
    }

    var body: some View {
        FlowLayout(spacing: Theme.Spacing.sm, rowSpacing: Theme.Spacing.sm) {
            ForEach(ordered, id: \.self) { weekday in
                chip(weekday)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            chipWidth = max(60, ((width - 3 * Theme.Spacing.sm) / 4).rounded(.down) - 1)
        }
        .sensoryFeedback(.selection, trigger: days)
    }

    private func chip(_ weekday: Int) -> some View {
        let isOn = days.contains(weekday)
        return Button {
            if isOn {
                if days.count > 1 { days.remove(weekday) }
            } else {
                days.insert(weekday)
            }
        } label: {
            Text(Calendar.current.shortWeekdaySymbols[weekday - 1])
                .font(Theme.Typeface.headline)
                .foregroundStyle(isOn ? Theme.onAccent : Theme.accent)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minWidth: chipWidth, minHeight: 50)
                .background(isOn ? Theme.accent : Theme.accentSoft, in: .capsule)
                .contentShape(.capsule)
                .animation(Motion.quick, value: isOn)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(Calendar.current.weekdaySymbols[weekday - 1])
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
