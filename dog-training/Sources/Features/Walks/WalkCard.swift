import MapKit
import SwiftData
import SwiftUI

/// Biscuit waiting in the park with Start walking. During a walk he walks on through the park as the metres
/// add up, the map and the numbers unfold under him, and the same button stops the walk.
struct WalkCard: View {
    /// Called with the walk that was saved.
    let onSaved: (PersistentIdentifier) -> Void

    @Environment(AppModel.self) private var model
    @Environment(WalkTracker.self) private var tracker
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var camera: MapCameraPosition = .userLocation(followsHeading: false, fallback: .automatic)
    @State private var asksToStop = false
    @State private var starts = 0
    @State private var saves = 0

    private var isWalking: Bool { tracker.isTracking }

    /// Every hundred metres take him one step further through the park, and back again.
    private var place: Double {
        guard isWalking else { return 0.3 }
        let step = Int(tracker.meters / 100) % 8
        return 0.42 + 0.1 * Double(step < 5 ? step : 8 - step)
    }

    var body: some View {
        VStack(spacing: 0) {
            SceneStage(scenes: [.park], place: place, pose: isWalking ? .walk : .sit, size: 150, zoom: 1.15)
                .frame(height: Theme.Size.heroTile)
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                if isWalking {
                    live
                        .transition(Unfold())
                } else {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text("Walk with \(model.dog.name)")
                            .font(Theme.Typeface.title2)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text("Track the route, time and distance. It goes on with the screen locked.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(WordSwap())
                }
                PrimaryButton(title: isWalking ? "Stop walking" : "Start walking", fill: isWalking ? Theme.danger : Theme.accent) {
                    if isWalking {
                        asksToStop = true
                    } else {
                        starts += 1
                        tracker.start()
                    }
                }
                .confirmationDialog("Finish this walk?", isPresented: $asksToStop, titleVisibility: .visible) {
                    Button("Save the walk", action: save)
                    Button("Delete it", role: .destructive) { _ = tracker.stop() }
                    Button("Keep walking", role: .cancel) {}
                }
            }
            .padding(Theme.Spacing.md)
        }
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .animation(Motion.reduced(Motion.stage, reduceMotion: reduceMotion), value: isWalking)
        .animation(Motion.reduced(Motion.unfold, reduceMotion: reduceMotion), value: tracker.hasSignal)
        .sensoryFeedback(.impact(weight: .medium), trigger: starts)
        .sensoryFeedback(.success, trigger: saves)
    }

    private var live: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.sm) {
                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    let seconds = max(0, Int(timeline.date.timeIntervalSince(tracker.startedAt ?? timeline.date)))
                    number(WalkFormat.clock(seconds), "Time")
                        .motion(Motion.tick, value: seconds)
                }
                number(WalkFormat.distance(tracker.meters, kilometres: model.usesKilometres), "Distance")
                    .motion(Motion.tick, value: tracker.meters)
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
            Map(position: $camera, interactionModes: .zoom) {
                UserAnnotation()
                if tracker.points.count > 1 {
                    MapPolyline(coordinates: tracker.points)
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.path, lineCap: .round, lineJoin: .round))
                }
            }
            .mapControls { MapUserLocationButton() }
            .frame(height: Theme.Size.map)
            .clipShape(.rect(cornerRadius: Theme.Radius.row))
            .accessibilityLabel("Map of the walk so far")
            if !tracker.hasSignal {
                Label("No location right now. The time still counts.", systemImage: "location.slash")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(Unfold())
            }
        }
    }

    private func number(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value)
                .font(Theme.Typeface.title.monospacedDigit())
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func save() {
        guard let result = tracker.stop() else { return }
        let walk = Walk(name: WalkFormat.name(for: result.startedAt), startedAt: result.startedAt,
                        seconds: result.seconds, meters: result.meters, route: result.route)
        context.insert(walk)
        // Saved at once so the walk has its permanent id before its page opens.
        try? context.save()
        saves += 1
        onSaved(walk.persistentModelID)
    }
}
