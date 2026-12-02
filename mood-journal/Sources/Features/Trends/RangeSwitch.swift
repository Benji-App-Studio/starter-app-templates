import SwiftUI

/// 7, 30 or 90 days as three words on the page, the chosen one in ink and underlined, like the
/// note's "Grateful for / On my mind" switch. The screen gives the selection haptic.
struct RangeSwitch: View {
    @Binding var selection: TrendRange

    var body: some View {
        HStack(spacing: Theme.Spacing.lg) {
            ForEach(TrendRange.allCases) { range in
                Button {
                    selection = range
                } label: {
                    Text(range.label)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(range == selection ? Theme.ink : Theme.secondary)
                        .monospacedDigit()
                        .lineLimit(1)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(Theme.ink)
                                .frame(height: Theme.Size.hairline * 2)
                                .opacity(range == selection ? 1 : 0)
                        }
                        .frame(minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Last \(range.label)")
                .accessibilityAddTraits(range == selection ? .isSelected : [])
            }
            Spacer(minLength: 0)
        }
        .animation(Motion.quick, value: selection)
    }
}
