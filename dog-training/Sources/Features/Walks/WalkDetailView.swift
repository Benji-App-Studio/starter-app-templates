import MapKit
import SwiftData
import SwiftUI

/// One walk: the route on a map (or Biscuit for a walk added by hand), the numbers, Edit and Delete.
struct WalkDetailView: View {
    let walkID: PersistentIdentifier

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var confirmsDelete = false

    /// Set before the delete, so the page never reads a walk that is gone.
    @State private var removed = false

    private var walk: Walk? {
        guard !removed, let walk = context.model(for: walkID) as? Walk, !walk.isDeleted else { return nil }
        return walk
    }

    var body: some View {
        if let walk {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    if walk.coordinates.count > 1 {
                        Map(initialPosition: .automatic, interactionModes: [.zoom, .pan]) {
                            MapPolyline(coordinates: walk.coordinates)
                                .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.path, lineCap: .round, lineJoin: .round))
                            if let first = walk.coordinates.first {
                                Annotation("Start", coordinate: first) {
                                    Circle().fill(Theme.mint).frame(width: 14, height: 14)
                                }
                            }
                        }
                        .frame(height: Theme.Size.map)
                        .clipShape(.rect(cornerRadius: Theme.Radius.card))
                        .accessibilityLabel("Map of the route")
                    } else {
                        ArtTile(pose: .walk, fill: Theme.mintSoft, size: Theme.Size.stepArt)
                            .frame(maxWidth: .infinity)
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(walk.name)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                        Text("\(walk.startedAt.formatted(date: .complete, time: .shortened))")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                    StatRow {
                        StatTile(value: WalkFormat.duration(walk.seconds), label: "Time")
                        StatTile(value: WalkFormat.distance(walk.meters, kilometres: model.usesKilometres), label: "Distance")
                        StatTile(value: walk.endedAt.formatted(date: .omitted, time: .shortened), label: "Ended")
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.background)
            .navigationTitle(walk.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Edit", systemImage: "pencil") { editing = true }
                        Button("Delete", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel("Walk actions")
                }
            }
            .sheet(isPresented: $editing) { WalkEditor(walk: walk) }
            .confirmationDialog("Delete this walk?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    removed = true
                    context.delete(walk)
                    try? context.save()
                    dismiss()
                }
            } message: {
                Text("It comes off your statistics. This cannot be undone.")
            }
        } else {
            Theme.background.ignoresSafeArea()
        }
    }
}
