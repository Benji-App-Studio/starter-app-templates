import SwiftUI

/// One plan as a card: the price and how it is billed, a trial or "No subscription" caption in accent,
/// and a round check at the right (filled when selected).
struct PlanRow: View {
    let plan: Plan
    let config: PlanConfig
    let isSelected: Bool
    let action: () -> Void
    /// The check grows a little with the text, capped so it always fits inside the row's margin.
    @ScaledMetric(relativeTo: .body) private var scaledCheck = Theme.Size.planCheck

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    AdaptiveStack(alignment: .leading, rowAlignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Text(plan.displayPrice)
                            .font(Theme.Typeface.labelStrong)
                            .foregroundStyle(Theme.ink)
                            .monospacedDigit()
                            .fixedSize()
                        Text(billing)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    if let note = noteText {
                        Text(note)
                            .font(Theme.Typeface.small)
                            .foregroundStyle(Theme.accentInk)
                    }
                }
                Spacer(minLength: Theme.Spacing.sm)
                ZStack {
                    Circle()
                        .fill(isSelected ? Theme.accent : Theme.surface)
                        .strokeBorder(isSelected ? Theme.accent : Theme.rail, lineWidth: Theme.Stroke.selected)
                    Image(systemName: "checkmark")
                        .font(.system(size: check * 0.5, weight: .bold))
                        .foregroundStyle(Theme.onAccent)
                        .opacity(isSelected ? 1 : 0)
                        .scaleEffect(isSelected ? 1 : 0.5)
                }
                .frame(width: check, height: check)
                .animation(Motion.quick, value: isSelected)
                .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.planRow)
            .selectionOutline(isSelected)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(plan.displayPrice), \(billing)\(noteText.map { ", \($0)" } ?? "")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var check: CGFloat { min(scaledCheck, Theme.Size.planCheck * 1.4) }

    private var billing: String {
        switch config.period {
        case "": "Billed once"
        case "year": "Billed annually"
        case "quarter": "Billed quarterly"
        case "month": "Billed monthly"
        case "week": "Billed weekly"
        default: "Billed every \(config.period)"
        }
    }

    private var noteText: String? {
        if let days = plan.trialDays { return "\(days) days free trial" }
        return config.note
    }
}
