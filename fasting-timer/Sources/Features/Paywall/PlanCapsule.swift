import SwiftUI

/// A plan as a glass capsule. The yearly one shows its weekly price and the saving against weekly.
struct PlanCapsule: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var detail: String {
        guard plan.id == .yearly else { return "Billed every \(plan.period)" }
        let perWeek = "\(plan.displayPricePerWeek) a week"
        return savingsPercent.map { "\(perWeek), save \($0)%" } ?? perWeek
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.opacity)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(plan.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .monospacedDigit()
                        .foregroundStyle(Theme.muted)
                }
                // At accessibility sizes the detail wraps to a second line instead of truncating.
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: Theme.Spacing.xs)
                Text(plan.displayPrice)
                    .font(Theme.Typeface.ratio)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(minHeight: Theme.Size.optionHeight)
            .contentShape(.capsule)
            .glassEffect(
                .regular.tint(isSelected ? Theme.accent.opacity(Theme.Tint.selected) : nil).interactive(),
                in: .capsule
            )
        }
        .buttonStyle(.plain)
        .animation(Motion.quick, value: isSelected)
        .accessibilityLabel("\(plan.title), \(plan.displayPrice) a \(plan.period). \(detail)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
