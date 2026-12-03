import SwiftUI

/// A round control: the whole disc is the tap target and dims and settles slightly when pressed.
struct DiscButtonStyle: ButtonStyle {
    let diameter: CGFloat
    var fill: Color = Theme.veil
    var foreground: Color = Theme.ink

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            // The disc is a fixed size, so its symbol stops growing before it would overflow.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .foregroundStyle(foreground)
            .frame(width: diameter, height: diameter)
            .background(fill, in: .circle)
            .contentShape(.circle)
            .scaleEffect(configuration.isPressed ? Theme.Press.scale : 1)
            .opacity(configuration.isPressed ? Theme.Press.opacity : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
