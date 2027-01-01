import SwiftUI

/// Dot rolled up into a ball, for rolling over paper and along the tab bar.
struct DotBall: View {
    var mood = DotMood.cheer
    /// Blinks and moves its leaf. Off while Dot rolls over a sheet, where nobody could see it.
    var isAwake = false

    var body: some View {
        Group {
            if isAwake {
                DotClock { ball(time: $0) }
            } else {
                ball(time: 0)
            }
        }
        .accessibilityHidden(true)
    }

    private func ball(time: TimeInterval) -> some View {
        Canvas { context, canvas in
            DotDrawing(mood: mood, time: time).rolled(in: &context, size: canvas)
        }
    }
}
