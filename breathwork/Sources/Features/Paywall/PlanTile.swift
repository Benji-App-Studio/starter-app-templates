import SwiftUI

/// One plan: the name, what is paid, and what is special about it. Two stand side by side.
struct PlanTile: View {
    let plan: Plan
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 2) {
                Text(plan.title).font(Theme.Typeface.callout.weight(.semibold))
                Text(plan.displayPrice)
                    .font(Theme.Typeface.title.monospacedDigit())
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text("a \(plan.period)").font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                Spacer(minLength: 4)
                Text(note).font(Theme.Typeface.caption.weight(.semibold))
            }
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(Theme.Spacing.sm)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2.5 : 1)
            }
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    Image(systemName: "checkmark.circle.fill").font(.body).foregroundStyle(Theme.accent).padding(10)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.97))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private var note: String {
        if let days = plan.trialDays { return "\(days) days free" }
        return plan.displayPricePerMonth.map { "\($0) a month" } ?? "Month by month"
    }
}
