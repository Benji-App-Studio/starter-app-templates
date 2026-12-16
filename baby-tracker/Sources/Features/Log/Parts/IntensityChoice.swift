import SwiftUI

/// Mild, Moderate, Severe as three dots that deepen in tone, ringed when chosen. Nothing is chosen until
/// someone taps, so opening the sheet never counts as a change.
struct IntensityChoice: View {
    @Binding var selection: String?
    @ScaledMetric(relativeTo: .footnote) private var size: CGFloat = 36

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(Intensity.allCases.enumerated()), id: \.element) { index, level in
                let isOn = selection == level.rawValue
                Button {
                    selection = isOn ? nil : level.rawValue
                } label: {
                    VStack(spacing: Theme.Spacing.xs) {
                        Circle()
                            .fill(Theme.accent.opacity([0.3, 0.6, 1][index]))
                            .padding(isOn ? 4 : 0)
                            .overlay { Circle().strokeBorder(isOn ? Theme.ink : .clear, lineWidth: 1.5) }
                            .frame(width: size, height: size)
                        Text(level.title)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.minTap)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(level.title)
                .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
            }
        }
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
