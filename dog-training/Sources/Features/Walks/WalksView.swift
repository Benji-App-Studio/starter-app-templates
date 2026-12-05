import MapKit
import SwiftData
import SwiftUI

/// Walks: start a live walk (map, timer, distance, Stop), statistics for today, the week, the month
/// or all time, recent walks, and Add walking for one done without the phone.
struct WalksView: View {
    @Environment(AppModel.self) private var model
    @Environment(WalkTracker.self) private var tracker
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \Walk.startedAt, order: .reverse) private var walks: [Walk]
    @State private var range: WalkRange = .week
    @State private var adding = false
    @State private var finished = 0
    @State private var started = 0

    private var inRange: [Walk] { walks.filter { range.contains($0.startedAt) } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    TabHeader()
                    if tracker.isTracking {
                        LiveWalkPanel(onStop: stop)
                            .transition(.opacity)
                    } else {
                        startCard
                            .transition(.opacity)
                    }
                    if tracker.state == .denied {
                        deniedNote
                    }
                    statistics
                    recent
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.screen, value: tracker.isTracking)
                .animation(Motion.quick, value: range)
            }
            .scrollIndicators(.hidden)
            .statusBarScrim()
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .appDestinations()
        }
        .sheet(isPresented: $adding) { WalkEditor(walk: nil) }
        .sensoryFeedback(.success, trigger: finished)
        .sensoryFeedback(.impact(weight: .medium), trigger: started)
        .sensoryFeedback(.selection, trigger: range)
    }

    private var startCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Live walking")
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("Every walk is bonding time. Track the route, time and distance.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Mascot(pose: .walk, size: Theme.Size.smallArt)
            }
            PrimaryButton(title: "Start walking") {
                started += 1
                tracker.start()
            }
            LinkButton(title: "Add a walk by hand", color: Theme.accent) { adding = true }
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.mintSoft, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private var deniedNote: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Location is off for \(AppConfig.name)")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text("Live walks need your location while the app is in use. You can still add walks by hand.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
            HStack {
                LinkButton(title: "Open Settings", color: Theme.accent) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                LinkButton(title: "Not now") { tracker.dismissDenied() }
            }
        }
        .card()
    }

    private var statistics: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Statistics")
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Picker("Range", selection: $range) {
                ForEach(WalkRange.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            HStack(spacing: Theme.Spacing.sm) {
                StatTile(value: WalkFormat.duration(inRange.reduce(0) { $0 + $1.seconds }), label: "Walking time")
                StatTile(value: WalkFormat.distance(inRange.reduce(0) { $0 + $1.meters }, kilometres: model.usesKilometres),
                         label: "Distance")
                StatTile(value: "\(inRange.count)", label: inRange.count == 1 ? "Walk" : "Walks")
            }
        }
    }

    @ViewBuilder private var recent: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text("Recent walks")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button { adding = true } label: {
                    Label("Add walking", systemImage: "plus")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.tapTarget)
                }
                .buttonStyle(PressStyle())
            }
            if walks.isEmpty {
                EmptyState(pose: .walk, title: "No walks yet", message: "Start a live walk or add one by hand.")
            } else {
                ForEach(walks.prefix(12)) { walk in
                    NavigationLink(value: Route.walk(walk.persistentModelID)) {
                        WalkRow(walk: walk, kilometres: model.usesKilometres)
                    }
                    .buttonStyle(PressStyle())
                    .transition(.opacity)
                }
            }
        }
        .motion(Motion.quick, value: walks.count)
    }

    private func stop() {
        guard let result = tracker.stop() else { return }
        let hour = Calendar.current.component(.hour, from: result.startedAt)
        let name = hour < 12 ? "Morning walk" : hour < 17 ? "Afternoon walk" : "Evening walk"
        context.insert(Walk(name: name, startedAt: result.startedAt, seconds: result.seconds, meters: result.meters, route: result.route))
        finished += 1
    }
}
