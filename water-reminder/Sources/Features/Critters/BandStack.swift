import SwiftUI

/// The day's drinks as coloured layers, first drink at the bottom, scaled so the goal fills the frame.
struct BandStack: View {
    let bands: [IntakeBand]
    let goalMl: Int
    let ripples: Bool

    var body: some View {
        GeometryReader { geo in
            let heights = Self.heights(bands: bands, goalMl: goalMl, total: geo.size.height)
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                if let top = bands.last, heights.last ?? 0 > 0 {
                    TimelineView(.animation(paused: !ripples)) { context in
                        WaveCap(phase: ripples ? context.date.timeIntervalSinceReferenceDate * 2.2 : 0)
                            .fill(Color(light: top.colorHex, dark: top.colorHex))
                    }
                    .frame(height: 12)
                    .padding(.bottom, -1)
                }
                ForEach(Array(zip(bands, heights)).reversed(), id: \.0.id) { band, height in
                    Color(light: band.colorHex, dark: band.colorHex)
                        .frame(height: height)
                }
            }
        }
    }

    /// Each band's height: its share of the goal, shrunk together once the goal is passed.
    static func heights(bands: [IntakeBand], goalMl: Int, total: CGFloat) -> [CGFloat] {
        let sum = bands.reduce(0) { $0 + $1.hydrationMl }
        let scale = Double(max(sum, max(goalMl, 1)))
        let usable = total - 12
        return bands.map { CGFloat(Double($0.hydrationMl) / scale) * usable }
    }
}
