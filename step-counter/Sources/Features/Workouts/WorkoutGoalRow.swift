import SwiftUI

/// One goal choice: a radio dot, its name over the value, and − / + that also pick it.
struct WorkoutGoalRow: View {
    let symbol: String
    let title: String
    let value: String
    let isSelected: Bool
    let canDecrease: Bool
    let canIncrease: Bool
    let select: () -> Void
    let decrease: () -> Void
    let increase: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: select) {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                        .font(.title3)
                        .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                        .contentTransition(.symbolEffect(.replace))
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Label(title, systemImage: symbol)
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.secondary)
                        Text(value)
                            .font(Theme.Typeface.title3)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText())
                    }
                    Spacer(minLength: Theme.Spacing.xs)
                }
                .frame(maxHeight: .infinity)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            round("minus", label: "Lower", enabled: canDecrease, action: decrease)
            round("plus", label: "Raise", enabled: canIncrease, action: increase)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.choiceRow + Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
        }
        .animation(Motion.quick, value: isSelected)
    }

    private func round(_ symbol: String, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.bold))
                .dynamicTypeSize(...Theme.TypeCap.glyph)
                .foregroundStyle(enabled ? Theme.ink : Theme.muted)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .background(Theme.raised, in: .circle)
        }
        .buttonStyle(PressStyle())
        .disabled(!enabled)
        .accessibilityLabel("\(label) the \(title.lowercased()) goal")
    }
}
