import SwiftUI

/// An illustrated choice (emotions, moods, weather). Single-select; tapping the selected tile again
/// clears it.
struct FaceTile: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let title: String
    let art: Art
    let isSelected: Bool
    /// Beside other tiles in an `EvenGrid`; the emotion ring places its tiles itself.
    var fillsHeight = false
    var size = Theme.Size.face
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                art.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
                    .scaleEffect(isSelected && !reduceMotion ? Theme.Scale.selected : 1)
                Text(title)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(isSelected ? Theme.accentInk : Theme.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(Theme.Scale.label)
            }
            .padding(Theme.Spacing.xs)
            .frame(maxWidth: .infinity, maxHeight: fillsHeight ? .infinity : nil, alignment: .top)
            .selectionOutline(isSelected)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
