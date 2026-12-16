import SwiftUI

/// Icon, title, an optional accessory (the unit pill) and the value with a chevron.
/// An open row hides its value and turns the chevron down, the way the wheel below it takes over.
struct BodyFieldRow<Accessory: View>: View {
    let symbol: String
    let title: String
    let value: String
    let isOpen: Bool
    let toggle: () -> Void
    @ViewBuilder var accessory: Accessory

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: toggle) {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: symbol)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.glyphColumn)
                        .accessibilityHidden(true)
                    Text(title)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                }
                .frame(maxHeight: .infinity)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(title), \(value)")
            .accessibilityHint(isOpen ? "Hides the picker" : "Shows a picker")
            if isOpen { accessory }
            Button(action: toggle) {
                HStack(spacing: Theme.Spacing.xs) {
                    Spacer(minLength: 0)
                    if !isOpen {
                        Text(value)
                            .font(Theme.Typeface.body)
                            .monospacedDigit()
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(1)
                            .contentTransition(.numericText())
                    }
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(isOpen ? Theme.accent : Theme.muted)
                        .rotationEffect(.degrees(isOpen ? 90 : 0))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
        }
        .frame(minHeight: Theme.Size.fieldRow)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(isOpen ? .isSelected : [])
    }
}
