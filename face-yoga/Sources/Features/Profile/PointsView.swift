import SwiftData
import SwiftUI

/// Where the points came from, newest first.
struct PointsView: View {
    @Query(sort: \PointsEvent.date, order: .reverse) private var events: [PointsEvent]

    var body: some View {
        List {
            Section {
                LabeledContent("Total points") {
                    Text("\(events.reduce(0) { $0 + $1.points })")
                        .font(Theme.Typeface.headline.monospacedDigit())
                        .foregroundStyle(Theme.gold)
                }
            }
            Section("History") {
                ForEach(events) { event in
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: event.kind?.symbol ?? "star")
                            .foregroundStyle(Theme.accent)
                            .frame(width: Theme.Size.icon)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(event.kind?.title ?? "Points").font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                            Text(event.date, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated))
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.muted)
                        }
                        Spacer()
                        Text("+\(event.points)")
                            .font(Theme.Typeface.headline.monospacedDigit())
                            .foregroundStyle(Theme.gold)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .overlay {
            if events.isEmpty {
                ContentUnavailableView("No points yet", systemImage: "star.circle",
                                       description: Text("Finish a routine, log the diary or check in to earn your first point."))
            }
        }
        .navigationTitle("Training Points")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }
}
