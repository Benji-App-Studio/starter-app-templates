import SwiftUI

/// Icon, title, an optional accessory (the unit pill) and the value with a chevron.
/// An open row hides its value and turns the chevron down, the way the wheel below it takes over.
/// At accessibility sizes the icon goes and the value sits under the title, so nothing breaks or truncates.
struct BodyFieldRow<Accessory: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let symbol: String
    let title: String
    let value: String
    let isOpen: Bool
    let toggle: () -> Void
    @ViewBuilder var accessory: Accessory

    var body: some View {
        if typeSize.isAccessibilitySize { stacked } else { inline }
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(isOpen ? Theme.accent : Theme.muted)
            .rotationEffect(.degrees(isOpen ? 90 : 0))
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Button(action: toggle) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(title)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                        Spacer(minLength: 0)
                        chevron
                    }
                    if !isOpen {
                        Text(value)
                            .font(Theme.Typeface.body)
                            .monospacedDigit()
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, Theme.Spacing.sm)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(title), \(value)")
            .accessibilityHint(isOpen ? "Hides the picker" : "Shows a picker")
            .accessibilityAddTraits(isOpen ? .isSelected : [])
            if isOpen { accessory }
        }
    }

    private var inline: some View {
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
                    chevron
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
