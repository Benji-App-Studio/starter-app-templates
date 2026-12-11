import SwiftUI

/// A palette as a card: its paints in two rows over its name. The active one is outlined.
struct PaletteCard: View {
    let palette: ColorPalette
    let isActive: Bool
    var selected: Paint?
    let onPick: (Paint) -> Void
    let onActivate: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            let rows = palette.paints.count > 5 ? [Array(palette.paints.prefix(4)), Array(palette.paints.dropFirst(4))] : [palette.paints]
            ForEach(rows.indices, id: \.self) { index in
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(rows[index]) { paint in
                        Button {
                            onPick(paint)
                        } label: {
                            SwatchDot(paint: paint, isSelected: isActive && paint == selected)
                                .frame(minWidth: 36, minHeight: 36)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("Color \(paint.hexString)")
                    }
                }
            }
            Text(palette.name)
                .font(Theme.Typeface.callout.weight(isActive ? .semibold : .regular))
                .foregroundStyle(isActive ? Theme.accent : Theme.ink)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(isActive ? Theme.accent : .clear, lineWidth: 2)
        }
        .contentShape(.rect(cornerRadius: Theme.Radius.control))
        .onTapGesture(perform: onActivate)
        .animation(Motion.quick, value: isActive)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(palette.name) palette")
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
