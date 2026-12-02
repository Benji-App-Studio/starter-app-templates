import SwiftUI

/// One tick per hour around the outside of the ring, every sixth one longer-weighted. Drawn as
/// four layers (lit or not, major or not); a tick is lit when it falls inside the arc, and because
/// `start` and `length` animate, the ticks light up together with the arc.
@Animatable
nonisolated struct HourTicks: Shape {
    var start: Double
    var length: Double
    @AnimatableIgnored var count: Int
    @AnimatableIgnored var stroke: CGFloat
    @AnimatableIgnored var lit: Bool
    @AnimatableIgnored var major: Bool

    nonisolated func path(in rect: CGRect) -> Path {
        let ring = RingGeometry(in: rect, stroke: stroke)
        var path = Path()
        guard count > 0 else { return path }
        for index in 0..<count where (index % 6 == 0) == major && isLit(index) == lit {
            let fraction = Double(index) / Double(count)
            path.move(to: ring.point(at: fraction, radius: ring.tickInner))
            path.addLine(to: ring.point(at: fraction, radius: ring.tickOuter))
        }
        return path
    }

    private func isLit(_ index: Int) -> Bool {
        guard length > 0 else { return false }
        let fraction = Double(index) / Double(count)
        let offset = (fraction - start).truncatingRemainder(dividingBy: 1)
        return (offset < 0 ? offset + 1 : offset) < min(length, 1) - 0.0001
    }
}
