import SwiftUI

/// The mark at the end of an option row or on a tile: an empty ring, or a filled disc with a check.
struct SelectionMark: View {
    let isSelected: Bool
    var size: CGFloat = Theme.Size.mark

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(Theme.muted.opacity(0.6), lineWidth: 1.5)
                .opacity(isSelected ? 0 : 1)
            Circle()
                .fill(Theme.action)
                .scaleEffect(isSelected ? 1 : 0.4)
                .opacity(isSelected ? 1 : 0)
            Image(systemName: "checkmark")
                .font(.system(size: size * 0.46, weight: .bold))
                .foregroundStyle(Theme.onAction)
                .opacity(isSelected ? 1 : 0)
        }
        .frame(width: size, height: size)
        .animation(Motion.quick, value: isSelected)
        .accessibilityHidden(true)
    }
}
