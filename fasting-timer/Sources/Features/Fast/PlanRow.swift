import SwiftUI

struct PlanRow: View {
    let plan: FastingProtocol
    let isSelected: Bool
    let isLocked: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    private var stacked: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                layout {
                    Text(plan.id)
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
                        .frame(width: stacked ? nil : 64, alignment: .leading)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text("\(plan.fastHours)h fast · \(plan.eatHours)h eating")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text(plan.note).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                    }
                }
                Spacer(minLength: Theme.Spacing.xs)
                if isLocked {
                    Image(systemName: "lock.fill").foregroundStyle(Theme.muted)
                        .accessibilityLabel("Needs a subscription")
                } else {
                    CheckMark(isOn: isSelected)
                }
            }
            .padding(Theme.Spacing.md)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
            }
            .contentShape(.rect)
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
