import SwiftUI

/// A labelled slider on the darkroom panel, with its value as a signed number.
struct DarkroomSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.Darkroom.ink)
                .frame(width: 84, alignment: .leading)
            Slider(value: $value, in: range)
                .tint(Theme.Darkroom.accent)
                .accessibilityLabel(title)
                .accessibilityValue(display)
            Text(display)
                .font(Theme.Typeface.caption.monospacedDigit())
                .foregroundStyle(Theme.Darkroom.secondary)
                .frame(width: 40, alignment: .trailing)
        }
        .frame(minHeight: Theme.Size.tap)
    }

    private var display: String {
        let number = Int((value * 100).rounded())
        return range.lowerBound < 0 && number > 0 ? "+\(number)" : "\(number)"
    }
}
