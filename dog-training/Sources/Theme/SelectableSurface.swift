import SwiftUI

/// The two states every answer shares (rows, gender tiles, chips, plan tiles): unselected is an
/// outline on the page, selected is a white card lifted by the one soft shadow.
struct SelectableSurface<S: InsettableShape>: ViewModifier {
    let isSelected: Bool
    let shape: S

    func body(content: Content) -> some View {
        content
            .background {
                shape
                    .fill(isSelected ? Theme.surface : Theme.surface.opacity(0))
                    .shadow(color: isSelected ? Theme.shadow : .clear, radius: 8, y: 3)
            }
            .overlay {
                // The white lift alone is faint on a dark page, so the chosen one also gets the accent.
                shape.strokeBorder(isSelected ? Theme.accent : Theme.outline, lineWidth: isSelected ? 2 : Theme.Stroke.hairline)
            }
            .animation(Motion.quick, value: isSelected)
    }
}

extension View {
    func selectableSurface(isSelected: Bool, cornerRadius: CGFloat) -> some View {
        modifier(SelectableSurface(isSelected: isSelected, shape: RoundedRectangle(cornerRadius: cornerRadius)))
    }

    func selectableCapsule(isSelected: Bool) -> some View {
        modifier(SelectableSurface(isSelected: isSelected, shape: Capsule()))
    }
}
