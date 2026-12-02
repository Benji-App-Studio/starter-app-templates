import SwiftUI

/// History's workouts: this week's volume, eight weeks of bars and every finished session.
struct WorkoutsPane: View {
    let workouts: [Workout]
    let units: WeightUnit
    let onStart: () -> Void

    var body: some View {
        if workouts.isEmpty {
            EmptyState(
                mark: .stopwatch,
                title: "No workouts yet",
                message: "Finished workouts stack up here with their volume, sets and records.",
                actionTitle: "Start a workout",
                action: onStart
            )
            .padding(.horizontal, Theme.Spacing.gutter)
        } else {
            let weeks = WeekVolume.recent(workouts)
            let thisWeek = weeks.last?.volumeKg ?? 0
            let sessions = workouts.count { $0.startedAt >= DateMath.startOfWeek(.now) }
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                HeroNumber(
                    value: Formats.volume(thisWeek, units),
                    unit: units.rawValue,
                    caption: "Volume this week, \(Formats.count(sessions, "session"))"
                )
                TablePanel {
                    if weeks.allSatisfy({ $0.volumeKg == 0 }) {
                        Text("No volume logged in the last eight weeks. Your next workout starts the chart again.")
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(Theme.Spacing.md)
                    } else {
                        WeeklyVolumeChart(weeks: weeks, units: units)
                            .padding(Theme.Spacing.md)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)

            Section {
                TablePanel {
                    ForEach(workouts.enumerated(), id: \.element.id) { offset, workout in
                        if offset > 0 { TableDivider() }
                        NavigationLink(value: workout) {
                            SessionRow(workout: workout, units: units)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            } header: {
                TableSectionHeader(title: "Sessions")
            }
        }
    }
}
