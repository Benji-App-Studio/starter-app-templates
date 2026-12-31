import MapKit
import SwiftUI

/// The route of a finished walk. The line draws itself from the start, with Biscuit walking at its head,
/// and he stays at the end of it.
struct RouteMap: View {
    let coordinates: [CLLocationCoordinate2D]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// How much of the route is drawn, from 0 to 1.
    @State private var drawn = 0.0

    var body: some View {
        Map(initialPosition: .rect(frame), interactionModes: [.zoom, .pan]) {
            if let first = coordinates.first {
                Annotation("Start", coordinate: first, anchor: .center) {
                    Circle()
                        .fill(Theme.mint)
                        .strokeBorder(.white, lineWidth: 3)
                        .frame(width: 18, height: 18)
                }
            }
            let line = part
            if line.count > 1 {
                MapPolyline(coordinates: line)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.path, lineCap: .round, lineJoin: .round))
            }
            if let head = line.last {
                Annotation("", coordinate: head, anchor: .bottom) {
                    Mascot(pose: .walk, size: 58, moves: true, isPlaying: drawn < 1)
                        // His paws on the line, not the foot of his picture.
                        .offset(y: 58 * (1 - MascotPose.walk.ground))
                }
            }
        }
        .task { await draw() }
        .accessibilityLabel("Map of the route")
    }

    private func draw() async {
        guard !reduceMotion else {
            drawn = 1
            return
        }
        // After the page has slid in and the map has its tiles.
        try? await Task.sleep(for: .seconds(0.7))
        let start = Date.now
        let length = 2.6
        while drawn < 1, !Task.isCancelled {
            let time = min(Date.now.timeIntervalSince(start) / length, 1)
            drawn = time * time * (3 - 2 * time)
            try? await Task.sleep(for: Motion.frame)
        }
    }

    /// The drawn part, with a point of its own at the head so it moves evenly.
    private var part: [CLLocationCoordinate2D] {
        guard coordinates.count > 1, drawn < 1 else { return coordinates }
        let along = drawn * Double(coordinates.count - 1)
        let index = Int(along)
        let rest = along - Double(index)
        let from = coordinates[index], to = coordinates[index + 1]
        let head = CLLocationCoordinate2D(latitude: from.latitude + (to.latitude - from.latitude) * rest,
                                          longitude: from.longitude + (to.longitude - from.longitude) * rest)
        return Array(coordinates[...index]) + [head]
    }

    /// The whole route with room around it, so the map does not move while the line grows.
    private var frame: MKMapRect {
        let points = coordinates.map(MKMapPoint.init)
        let rect = points.reduce(MKMapRect.null) { $0.union(MKMapRect(origin: $1, size: MKMapSize(width: 0, height: 0))) }
        let room = max(rect.width, rect.height, 900) * 0.28
        return rect.insetBy(dx: -room, dy: -room * 1.3)
    }
}
