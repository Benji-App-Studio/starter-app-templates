import SwiftUI

/// The active palette's paints in one row under the canvas.
struct SwatchRow: View {
    let paints: [Paint]
    let selected: Paint
    let onPick: (Paint) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(paints) { paint in
                Button {
                    onPick(paint)
                } label: {
                    SwatchDot(paint: paint, isSelected: paint == selected)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Color \(paint.hexString)")
                .accessibilityAddTraits(paint == selected ? .isSelected : [])
            }
        }
        .frame(maxWidth: 420)
    }
}
