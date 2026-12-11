import SwiftUI

/// One round paint swatch. The selected one carries a centre dot.
struct SwatchDot: View {
    let paint: Paint
    var isSelected = false
    var size = Theme.Size.swatch

    var body: some View {
        Circle()
            .fill(paint.color)
            .frame(width: size, height: size)
            .overlay { Circle().strokeBorder(Theme.hairline) }
            .overlay {
                Circle()
                    .fill(paint.luminance > 0.75 ? Theme.paperInk : .white)
                    .frame(width: size * 0.32, height: size * 0.32)
                    .scaleEffect(isSelected ? 1 : 0.01)
                    .opacity(isSelected ? 1 : 0)
            }
            .animation(Motion.quick, value: isSelected)
    }
}
