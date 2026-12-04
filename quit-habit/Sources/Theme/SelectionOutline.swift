import SwiftUI

/// The selected state shared by answer rows, chips, tiles and plan rows: an accent border and wash.
struct SelectionOutline: ViewModifier {
    let isSelected: Bool
    var radius = Theme.Radius.control

    func body(content: Content) -> some View {
        content
            .background(isSelected ? Theme.accentWash : Theme.surface, in: .rect(cornerRadius: radius))
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .animation(Motion.quick, value: isSelected)
    }
}

extension View {
    func selectionOutline(_ isSelected: Bool, radius: CGFloat = Theme.Radius.control) -> some View {
        modifier(SelectionOutline(isSelected: isSelected, radius: radius))
    }
}
