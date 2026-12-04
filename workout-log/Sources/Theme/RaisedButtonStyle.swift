import SwiftUI

/// The game button: a coloured face on a darker lip. Pressing sinks the face onto the lip.
struct RaisedButtonStyle: ButtonStyle {
    var face: Color = Theme.accent
    var lip: Color = Theme.accentLip
    var isEnabled = true

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed && isEnabled
        configuration.label
            .background(face, in: .rect(cornerRadius: Theme.Radius.button))
            .offset(y: pressed ? Theme.Size.buttonLip : 0)
            .background(
                lip
                    .clipShape(.rect(cornerRadius: Theme.Radius.button))
                    .offset(y: Theme.Size.buttonLip)
            )
            .padding(.bottom, Theme.Size.buttonLip)
            .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
