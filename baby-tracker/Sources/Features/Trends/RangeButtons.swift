import SwiftUI

/// 1d / 7d / 14d as three outlined boxes on the Trends header; the chosen one is filled.
struct RangeButtons: View {
    @Binding var range: TrendRange

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(TrendRange.allCases) { option in
                let isOn = option == range
                Button {
                    range = option
                } label: {
                    Text(option.title)
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                        .frame(minWidth: 52, minHeight: 36)
                        .background(isOn ? Theme.accent : .clear, in: .rect(cornerRadius: Theme.Radius.field))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.field)
                                .strokeBorder(isOn ? Theme.accent : Theme.ink, lineWidth: 1.5)
                        }
                        .frame(minHeight: Theme.Size.minTap)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(option.longTitle)
                .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
            }
        }
        .animation(Motion.quick, value: range)
        .sensoryFeedback(.selection, trigger: range)
    }
}
