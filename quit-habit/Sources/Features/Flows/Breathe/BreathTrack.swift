import SwiftUI

/// The breath as a line in the wind: up to breathe in, level to hold, down to breathe out. The line runs
/// past Pip from the right, so what comes next can always be seen.
struct BreathTrack: View {
    let clock: BreathClock
    let time: Double
    let tint: Color
    /// Seconds that fit in the width, and where Pip rides.
    private let window = 13.0
    private let place = 0.34

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let past = line(in: size, from: 0, to: place)
            ZStack {
                line(in: size, from: 0, to: 1)
                    .stroke(Theme.rail, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                past.stroke(tint, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
                Art.pipCheer.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.breathWalker, height: Theme.Size.breathWalker)
                    .rotationEffect(.degrees(-9 * (clock.level(at: time + 0.4) - clock.level(at: time)) / 0.15))
                    .position(x: size.width * place, y: height(at: time, in: size) - Theme.Size.breathWalker * 0.32)
            }
        }
        .clipShape(.rect)
    }

    private func line(in size: CGSize, from start: Double, to end: Double) -> Path {
        var path = Path()
        let steps = 80
        path.addLines((0...steps).map { step in
            let x = start + (end - start) * Double(step) / Double(steps)
            return CGPoint(x: x * size.width, y: height(at: time + (x - place) * window, in: size))
        })
        return path
    }

    private func height(at time: Double, in size: CGSize) -> Double {
        // Before the start and after the end the line lies flat.
        let isInside = time > 0 && time < Double(clock.exercise.totalSeconds)
        let room = Theme.Size.breathWalker * 0.8
        return size.height - 8 - (size.height - 8 - room) * (isInside ? clock.level(at: time) : 0)
    }
}
