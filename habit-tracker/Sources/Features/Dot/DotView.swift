import SwiftUI

/// Dot, standing: blinks, and its leaf moves. Each time `hops` goes up, Dot jumps.
struct DotView: View {
    var mood = DotMood.smile
    var size: CGFloat = 80
    var hops = 0

    var body: some View {
        DotClock { time in
            Canvas { context, canvas in
                DotDrawing(mood: mood, time: time).standing(in: &context, size: canvas)
            }
        }
        .frame(width: size, height: size)
        .modifier(Hop(trigger: hops, height: size * 0.5))
        .accessibilityHidden(true)
    }
}
