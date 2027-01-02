import SwiftUI

/// The kitchen: the wall, Pip, the table with its cloth, and the candle. One scene from the first page to the last.
/// The room is painted by day; in the evening the light of the flame is laid over it.
struct TableScene: View {
    let candle: Candle
    let layout: TableLayout

    var body: some View {
        // Read here, so that a change draws a scene that stands still.
        let _ = candle.changes
        TimelineView(.animation(minimumInterval: candle.isMoving ? 1 / 60 : 1, paused: candle.isHidden)) { _ in
            let frame = CandleFrame(candle, at: .now)
            ZStack(alignment: .topLeading) {
                Room(sun: max(0, 1 - 1.6 * max(frame.candlelight, frame.dusk)))
                PipAtTable(pose: candle.pose, size: layout.pipSize(0), isMoving: candle.isMoving, isResting: candle.isHidden)
                    .scaleEffect(layout.pipSize(frame.panel) / layout.pipSize(0), anchor: .bottom)
                    .position(x: layout.pipX, y: layout.table(frame.panel) - layout.pipSize(0) / 2 + layout.pipSize(frame.panel) * 0.1 + 3)
                Cloth(layout: layout)
                    .offset(y: layout.table(frame.panel))
                Canvas { context, size in
                    let painter = CandlePainter(frame: frame, layout: layout)
                    painter.paintThings(&context, size: size)
                }
                Canvas { context, size in
                    LightPainter(frame: frame, layout: layout).paintDark(&context, size: size)
                }
                .blendMode(.multiply)
                Canvas { context, size in
                    LightPainter(frame: frame, layout: layout).paintLight(&context, size: size)
                }
            }
        }
        .compositingGroup()
        .accessibilityHidden(true)
    }
}
