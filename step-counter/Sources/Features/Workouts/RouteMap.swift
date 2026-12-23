import MapKit
import SwiftUI

/// A route drawn on the map. While recording it follows the person; afterwards it frames the route.
struct RouteMap: View {
    let route: [CLLocationCoordinate2D]
    var followsUser = false

    var body: some View {
        Map(initialPosition: followsUser ? .userLocation(fallback: .automatic) : .automatic, interactionModes: followsUser ? [] : [.pan, .zoom]) {
            if route.count > 1 {
                MapPolyline(coordinates: route)
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            }
            if let first = route.first {
                Annotation("Start", coordinate: first) {
                    Circle().fill(Theme.mint).stroke(.white, lineWidth: 2).frame(width: Theme.Size.dot, height: Theme.Size.dot)
                }
                .annotationTitles(.hidden)
            }
            if followsUser {
                UserAnnotation()
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .accessibilityLabel(route.count > 1 ? "Map of the route" : "Map")
    }
}
