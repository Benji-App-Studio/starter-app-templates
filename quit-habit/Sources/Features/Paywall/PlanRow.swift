import SwiftUI

/// One plan: radio, title, price per period, and a trial or "No subscription" note.
struct PlanRow: View {
    let plan: Plan
    let config: PlanConfig
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.unselected)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(plan.title)
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.ink)
                    if let note = noteText {
                        Text(note)
                            .font(Theme.Typeface.small)
                            .foregroundStyle(plan.trialDays != nil ? Theme.mint : Theme.secondary)
                    }
                }
                Spacer(minLength: Theme.Spacing.sm)
                Text(priceText)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
            }
            .padding(Theme.Spacing.md)
            .frame(minHeight: Theme.Size.answerRow)
            .selectionOutline(isSelected)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var priceText: String {
        config.period.isEmpty ? "\(plan.displayPrice) billed once" : "\(plan.displayPrice) / \(config.period)"
    }

    private var noteText: String? {
        if let days = plan.trialDays { return "\(days) days free trial" }
        return config.note
    }
}
