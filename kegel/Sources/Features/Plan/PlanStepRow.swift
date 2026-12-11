import SwiftUI

/// One step of today's plan: the timeline node on the left, a card on the right. The card is a
/// button unless the step has its own controls (the session dots), which then do the tapping.
struct PlanStepRow<Accessory: View>: View {
    let step: PlanStep
    let isDone: Bool
    let isLocked: Bool
    let isNext: Bool
    let isLast: Bool
    var detail: String?
    let action: (() -> Void)?
    @ViewBuilder var accessory: () -> Accessory

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            VStack(spacing: 0) {
                StepNode(isDone: isDone, isLocked: isLocked, isNext: isNext)
                if !isLast {
                    Rectangle()
                        .fill(isDone ? Theme.positive : Theme.track)
                        .frame(width: Theme.Stroke.selected)
                        .frame(maxHeight: .infinity)
                }
            }
            Group {
                if let action {
                    Button(action: action) { card }
                        .buttonStyle(PressStyle())
                } else {
                    card
                }
            }
            .padding(.bottom, Theme.Spacing.sm)
            .accessibilityHint(isLocked ? "Premium. Opens the upgrade." : "")
            .accessibilityValue(isDone ? "Done" : "")
        }
    }

    private var card: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(step.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(isDone ? Theme.muted : Theme.ink)
                Text(step.subtitle)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                accessory()
                if let detail {
                    Label(detail, systemImage: "clock")
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.faint)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: step.symbol)
                .font(Theme.Typeface.title3)
                .foregroundStyle(isLocked ? Theme.faint : Theme.accent)
                .frame(width: Theme.Size.iconWell + Theme.Spacing.xs, height: Theme.Size.iconWell + Theme.Spacing.xs)
                .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.small))
                .accessibilityHidden(true)
        }
        .card()
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
    }
}
