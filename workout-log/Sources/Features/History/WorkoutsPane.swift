import SwiftUI

/// History's workouts: this week's volume, eight weeks of bars, then every finished session under
/// its week's pinned header. With nothing logged the shape stays: a zero, the empty chart frame and
/// one add row where the sessions will land.
struct WorkoutsPane: View {
    let workouts: [Workout]
    let units: WeightUnit
    let onStart: () -> Void

    var body: some View {
        let weeks = WeekVolume.recent(workouts)
        let thisWeek = weeks.last?.volumeKg ?? 0
        let sessions = workouts.count { $0.startedAt >= DateMath.startOfWeek(.now) }
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            HeroNumber(
                value: Formats.volume(thisWeek, units),
                unit: units.rawValue,
                caption: "Volume this week, \(Formats.count(sessions, "session"))"
            )
            WeeklyVolumeChart(weeks: weeks, units: units)
                .padding(Theme.Spacing.md)
                .cardBackground()
        }
        .padding(.horizontal, Theme.Spacing.gutter)

        if workouts.isEmpty {
            Section {
                AddRow(title: "Log your first workout", detail: "Each session lands here with its volume, sets and records", systemImage: "play.fill", action: onStart)
                    .padding(.horizontal, Theme.Spacing.gutter)
            } header: {
                TableSectionHeader(title: "Sessions")
            }
        } else {
            ForEach(SessionWeek.group(workouts)) { week in
                Section {
                    VStack(spacing: 0) {
                        ForEach(week.workouts.enumerated(), id: \.element.id) { offset, workout in
                            if offset > 0 { TableDivider() }
                            NavigationLink {
                                WorkoutDetailView(workout: workout)
                            } label: {
                                SessionRow(workout: workout, units: units)
                            }
                            .buttonStyle(PressStyle())
                        }
                    }
                    .cardBackground()
                    .padding(.horizontal, Theme.Spacing.gutter)
                } header: {
                    TableSectionHeader(title: Formats.weekTitle(week.start, isCurrent: week.isCurrent)) {
                        Text("\(Formats.count(week.workouts.count, "session")), \(Formats.volume(week.volumeKg, units)) \(units.rawValue)")
                            .font(Theme.Typeface.column)
                            .foregroundStyle(week.isCurrent ? Theme.accent : Theme.muted)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(Theme.Fit.label)
                    }
                }
            }
        }
    }
}
