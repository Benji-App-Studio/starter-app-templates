import SwiftUI

/// Draws the water, what falls into it and who floats on it. It fills the whole screen behind every page.
struct WaterScene: View {
    let water: WaterBody
    @Environment(\.colorScheme) private var scheme
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        let _ = water.revision
        TimelineView(.animation(paused: !water.isMoving || water.isHidden || scenePhase != .active)) { time in
            Canvas(rendersAsynchronously: false) { context, size in
                water.size = size
                water.advance(to: time.date)
                WaterPainter(water: water, colors: WaterColors(scheme), size: size).paint(&context)
            }
        }
        .ignoresSafeArea()
        .contentShape(.rect)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { water.stir(at: $0.location.x / max(water.size.width, 1), by: -46) }
        )
        .accessibilityHidden(true)
    }
}
