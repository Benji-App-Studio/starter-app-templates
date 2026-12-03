import SwiftUI

/// Darkens and quiets the room while a focus session runs, without tinting transparent corners.
struct Dimmed: ViewModifier {
    let on: Bool

    func body(content: Content) -> some View {
        content
            .brightness(on ? -0.32 : 0)
            .saturation(on ? 0.55 : 1)
            .allowsHitTesting(!on)
            .animation(Motion.tint, value: on)
    }
}
