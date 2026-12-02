import SwiftUI

/// The curved colour field: a soft band, the five-colour track over it, and a dot at each mood.
struct DialTrack: View {
    let geometry: DialGeometry

    var body: some View {
        let left = geometry.point(at: 0).x / geometry.width
        let right = geometry.point(at: 1).x / geometry.width
        ZStack {
            DialArc(geometry: geometry)
                .stroke(Theme.lifted.opacity(Theme.Opacity.dialUnderlay), style: StrokeStyle(lineWidth: DialMetrics.underlayWidth, lineCap: .round))
            DialArc(geometry: geometry)
                .stroke(
                    LinearGradient(
                        colors: Mood.allCases.map(Theme.mood),
                        startPoint: UnitPoint(x: left, y: 0.5),
                        endPoint: UnitPoint(x: right, y: 0.5)
                    ),
                    style: StrokeStyle(lineWidth: DialMetrics.trackWidth, lineCap: .round)
                )
            ForEach(Mood.allCases) { mood in
                Circle()
                    .fill(Theme.paper.opacity(Theme.Opacity.stepDot))
                    .frame(width: DialMetrics.stepDot, height: DialMetrics.stepDot)
                    .position(geometry.point(at: mood.progress))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: geometry.height)
        .accessibilityHidden(true)
    }
}
