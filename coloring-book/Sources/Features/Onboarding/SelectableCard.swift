import SwiftUI

/// The frame every quiz option sits in: a ring that turns to the accent when the option is picked,
/// with a small gap between the ring and the content. Tap to pick, tap again to unpick.
struct SelectableCard<Content: View>: View {
    let isSelected: Bool
    let label: String
    let action: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        Button(action: action) {
            content
                .padding(4)
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.control + 2)
                        .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2.5 : 1.5)
                }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
