import SwiftData
import SwiftUI

/// Walks: Biscuit in the park with Start walking, which turns into the live walk in place; then the numbers
/// for today, the week, the month or all time, and every walk so far.
struct WalksView: View {
    @Environment(AppModel.self) private var model
    @Environment(WalkTracker.self) private var tracker
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Walk.startedAt, order: .reverse) private var walks: [Walk]
    @State private var path: [Route] = []
    @State private var range: WalkRange = .week
    @State private var adding = false
    @State private var shown = 10

    private var inRange: [Walk] { walks.filter { range.contains($0.startedAt) } }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    TabHeader()
                    WalkCard { walk in path = [.walk(walk)] }
                    if tracker.state == .denied {
                        deniedNote
                            .transition(Unfold())
                    }
                    statistics
                    recent
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.reduced(Motion.unfold, reduceMotion: reduceMotion), value: tracker.state)
            }
            .scrollIndicators(.hidden)
            .tabPage()
            .statusBarScrim()
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .appDestinations()
        }
        .sheet(isPresented: $adding) { WalkEditor(walk: nil) }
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
            PillSegments(options: WalkRange.allCases, selection: $range) { $0.title }
            StatRow {
                StatTile(value: WalkFormat.duration(inRange.reduce(0) { $0 + $1.seconds }), label: "Walking time")
                StatTile(value: WalkFormat.distance(inRange.reduce(0) { $0 + $1.meters }, kilometres: model.usesKilometres),
                         label: "Distance")
                StatTile(value: "\(inRange.count)", label: inRange.count == 1 ? "Walk" : "Walks")
            }
            .motion(Motion.value, value: range)
        }
    }

    private var recent: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text("Recent walks")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button { adding = true } label: {
                    Label("Add a walk", systemImage: "plus")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
            if walks.isEmpty {
                EmptyState(pose: .walk, title: "No walks yet", message: "Start a live walk or add one by hand.")
                    .card()
            } else {
                RowCard(inset: Theme.Size.iconWell + Theme.Spacing.sm) {
                    ForEach(walks.prefix(shown)) { walk in
                        NavigationLink(value: Route.walk(walk.persistentModelID)) {
                            WalkRow(walk: walk, kilometres: model.usesKilometres)
                        }
                        .buttonStyle(PressStyle())
                    }
                    if walks.count > shown {
                        Button { shown += 20 } label: {
                            Text("Show more")
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                                .frame(maxWidth: .infinity, minHeight: Theme.Size.optionHeight)
                                .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
                .motion(Motion.unfold, value: shown)
            }
        }
        .motion(Motion.unfold, value: walks.count)
    }
}
