import SwiftUI

/// The part of the ring that is woven so far, clockwise from the bottom, with a round end like the end of
/// a bundle of straw.
struct Weave: View {
    let progress: Double

    var body: some View {
        GeometryReader { proxy in
            let side = proxy.size.width
            Circle()
                .trim(from: 0, to: progress)
                .stroke(style: StrokeStyle(lineWidth: side * 0.32, lineCap: progress > 0 && progress < 1 ? .round : .butt))
                .rotationEffect(.degrees(90))
                .padding(side * 0.1)
        }
    }
}
