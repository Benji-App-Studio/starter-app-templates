import SwiftUI

/// One step of the pain scale. The number sits on its colour in a column that joins up into one
/// ramp; the band's word sits beside the first step of each band. Picked, the whole row fills with
/// its colour, the word turns bold and a tick shows, so colour is never the only sign.
struct PainRow: View {
    let level: Int
    let isSelected: Bool
    let action: () -> Void

    /// The word shows on the first step of each band, and always on the picked one.
    private var word: String? {
        if isSelected { return PainWords.label(level) }
        return [0, 1, 4, 7, 10].contains(level) ? PainWords.label(level) : nil
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 0) {
                Text("\(level)")
                    .font((isSelected ? Theme.Typeface.title3 : Theme.Typeface.headline).monospacedDigit())
                    .foregroundStyle(Theme.onPain(level))
                    .frame(width: Theme.Size.painNumberColumn)
                    .frame(maxHeight: .infinity)
                    .background(Theme.pain(level))
                HStack(spacing: Theme.Spacing.xs) {
                    if let word {
                        Text(word)
                            .font(isSelected ? Theme.Typeface.headline : Theme.Typeface.caption.weight(.medium))
                            .foregroundStyle(isSelected ? Theme.onPain(level) : Theme.faint)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    Spacer(minLength: 0)
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(Theme.Typeface.callout.weight(.bold))
                            .foregroundStyle(Theme.onPain(level))
                            .transition(.opacity)
                            .accessibilityHidden(true)
                    }
                }
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(maxHeight: .infinity)
                .background(Theme.pain(level).opacity(isSelected ? 1 : 0))
            }
            .frame(height: Theme.Size.painStep)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .motion(Motion.quick, value: isSelected)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityLabel("\(level), \(PainWords.label(level))")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
