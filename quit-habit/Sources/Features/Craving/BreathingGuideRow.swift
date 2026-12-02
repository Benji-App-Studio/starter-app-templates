import SwiftUI

struct BreathingGuideRow: View {
    let phase: BreathPhase
    let isCurrent: Bool
    let secondsLeft: Int

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: isCurrent ? "circle.fill" : "circle")
                .font(.footnote)
                .foregroundStyle(isCurrent ? Theme.accent : Theme.unselected)
                .frame(width: Theme.Size.symbol)
            Text(phase.label)
                .font(isCurrent ? Theme.Typeface.title : Theme.Typeface.label)
                .foregroundStyle(isCurrent ? Theme.ink : Theme.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(isCurrent ? "\(secondsLeft)" : "\(phase.seconds) s")
                .font(isCurrent ? Theme.Typeface.numeralSmall : Theme.Typeface.label)
                .foregroundStyle(isCurrent ? Theme.accentInk : Theme.secondary)
                .monospacedDigit()
                .contentTransition(.opacity)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.optionRow)
        .background(isCurrent ? Theme.surface : .clear, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(isCurrent ? Theme.accent : Theme.hairline, lineWidth: isCurrent ? Theme.Stroke.selected : Theme.Stroke.hairline)
        }
        .animation(Motion.quick, value: isCurrent)
    }
}
