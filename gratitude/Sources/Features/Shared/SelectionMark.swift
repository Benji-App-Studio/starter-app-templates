import SwiftUI

/// The round tick at the end of an option row: an empty ring, or a filled accent tick when chosen.
struct SelectionMark: View {
    let isSelected: Bool
    var isMulti = false

    var body: some View {
        ZStack {
            if isMulti {
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(isSelected ? Theme.accent : Theme.muted.opacity(0.6), lineWidth: 1.5)
                    .background(isSelected ? Theme.accent : .clear, in: .rect(cornerRadius: 6))
            } else {
                Circle()
                    .strokeBorder(isSelected ? Theme.accent : Theme.muted.opacity(0.6), lineWidth: 1.5)
                    .background(isSelected ? Theme.accent : .clear, in: .circle)
            }
            Image(systemName: "checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.onAccent)
                .opacity(isSelected ? 1 : 0)
                .scaleEffect(isSelected ? 1 : 0.5)
        }
        .frame(width: 24, height: 24)
        .animation(Motion.quick, value: isSelected)
        .accessibilityHidden(true)
    }
}
