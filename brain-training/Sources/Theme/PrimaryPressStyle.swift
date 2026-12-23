import SwiftUI

/// The chunky toy key behind every primary button: the fill sits on a darker under-layer and
/// sinks onto it while pressed. A disabled button keeps full opacity on the track colour, because
/// its fill already says so. With Reduce Motion the press dims instead of moving.
struct PrimaryPressStyle: ButtonStyle {
    var fill: Color = Theme.accent
    var deep: Color = Theme.accentDeep
    var isEnabled = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        let sinks = configuration.isPressed && isEnabled && !reduceMotion
        configuration.label
            .background(isEnabled ? fill : Theme.track, in: .capsule)
            .offset(y: sinks ? Theme.Size.buttonDepth : 0)
            .background(alignment: .bottom) {
                Capsule()
                    .fill(isEnabled ? deep : Theme.hairline)
                    .offset(y: Theme.Size.buttonDepth)
            }
            .padding(.bottom, Theme.Size.buttonDepth)
            .opacity(configuration.isPressed && reduceMotion ? Theme.Press.opacity : 1)
            .animation(Motion.press, value: configuration.isPressed)
    }
}
