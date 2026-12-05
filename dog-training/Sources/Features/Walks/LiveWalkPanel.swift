import MapKit
import SwiftUI

/// The walk in progress: a map following you with the route drawn, the running time, the distance
/// and Stop walking.
struct LiveWalkPanel: View {
    let onStop: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(WalkTracker.self) private var tracker
    @State private var camera: MapCameraPosition = .userLocation(followsHeading: false, fallback: .automatic)

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Map(position: $camera) {
                UserAnnotation()
                if tracker.points.count > 1 {
                    MapPolyline(coordinates: tracker.points)
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.path, lineCap: .round, lineJoin: .round))
                }
            }
            .mapControls { MapUserLocationButton() }
            .frame(height: Theme.Size.map)
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .accessibilityLabel("Map of the walk so far")
            HStack(spacing: Theme.Spacing.sm) {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let seconds = Int(context.date.timeIntervalSince(tracker.startedAt ?? context.date))
                    StatTile(value: WalkFormat.clock(max(0, seconds)), label: "Time")
                }
                StatTile(value: WalkFormat.distance(tracker.meters, kilometres: model.usesKilometres), label: "Distance")
                    .motion(Motion.tick, value: tracker.meters)
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
            PrimaryButton(title: "Stop walking", fill: Theme.danger, ink: Theme.onAccent, action: onStop)
        }
        .card()
    }
}
