import SwiftUI

/// One step of the pain scale: the number on its colour, wider and outlined when picked.
struct PainRow: View {
    let level: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text("\(level)")
                    .font(Theme.Typeface.headline.monospacedDigit())
                Spacer(minLength: 0)
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(Theme.Typeface.callout.weight(.bold))
                        .transition(.opacity)
                }
            }
            .foregroundStyle(Theme.onPain(level))
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .background(Theme.pain(level).opacity(isSelected ? 1 : 0.55), in: .rect(cornerRadius: Theme.Radius.small))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.small)
                    .strokeBorder(isSelected ? Theme.ink : Color.clear, lineWidth: Theme.Stroke.selected)
            }
            .scaleEffect(x: isSelected ? 1 : 0.94, anchor: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityLabel("\(level), \(PainWords.label(level))")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
