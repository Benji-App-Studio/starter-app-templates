import SwiftUI

/// ‹ Today ›: steps the Nutrition tab a day back or forward. Tomorrow is out of reach.
struct DaySwitcher: View {
    @Binding var day: Date

    private var isToday: Bool { DateMath.daysAgo(day) <= 0 }

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            arrow("chevron.left", label: "Previous day", isEnabled: true) { move(-1) }
            Text(Formats.relativeDate(day))
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.label)
                .contentTransition(.opacity)
                .frame(minWidth: Theme.Size.chip * 2)
            arrow("chevron.right", label: "Next day", isEnabled: !isToday) { move(1) }
        }
        .frame(maxWidth: .infinity)
        .animation(Motion.quick, value: day)
        .sensoryFeedback(.selection, trigger: day)
    }

    private func arrow(_ symbol: String, label: String, isEnabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(Theme.Icon.bar)
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
        .accessibilityLabel(label)
    }

    private func move(_ days: Int) {
        let next = DateMath.adding(days: days, to: day)
        guard DateMath.daysAgo(next) >= 0 else { return }
        day = DateMath.startOfDay(next)
    }
}
