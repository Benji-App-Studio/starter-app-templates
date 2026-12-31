import SwiftUI

/// One frame on the strip. `phase` is -1 before the page is in, 0 in place and 1 when it is gone.
/// Only one layer of a page draws the bar (`hasGap`); all of them travel the same way.
struct FilmFrame: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.windsForward) private var windsForward
    @State private var hasAppeared = false
    let phase: Double
    let hasGap: Bool

    func body(content: Content) -> some View {
        let gap = Motion.frameGap
        let side = windsForward ? -phase : phase
        // SwiftUI skips the way in under Reduce Motion, so the fade starts when the page appears,
        // a little after the old page begins to go, so the screen is never empty.
        let isVisible = !reduceMotion || (phase == 0 && hasAppeared)
        content
            .overlay(alignment: .leading) {
                if hasGap && !reduceMotion {
                    FilmGap()
                        .frame(width: gap)
                        .offset(x: -gap)
                        .ignoresSafeArea()
                }
            }
            .visualEffect { [reduceMotion] effect, proxy in
                effect.offset(x: reduceMotion ? 0 : side * (proxy.size.width + gap))
            }
            .opacity(isVisible ? 1 : 0)
            .animation(reduceMotion ? Motion.fade.delay(isVisible ? 0.05 : 0) : nil, value: isVisible)
            .onAppear { hasAppeared = true }
    }
}
