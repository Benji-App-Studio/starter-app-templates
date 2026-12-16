import SwiftUI

/// "Exercise" on Today: the minutes trained that day, the routines done and the areas they
/// covered, or a nudge to start one.
struct ExerciseDayCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let sessions: [WorkoutSession]
    let isToday: Bool
    let onStart: () -> Void

    private var minutes: Int { TrainingStats.minutes(sessions.reduce(0) { $0 + $1.seconds }) }
    private var areas: [FaceArea] {
        let covered = Set(sessions.flatMap(\.areas))
        return FaceArea.allCases.filter(covered.contains)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Exercise").font(Theme.Typeface.title3).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            if sessions.isEmpty {
                Text(isToday ? "No routine yet today. A few minutes is enough." : "No routine on this day.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if isToday {
                    LinkButton(title: "Go to today's routine", color: Theme.accent, action: onStart)
                        .padding(.leading, -Theme.Spacing.xs)
                }
            } else {
                Label("\(minutes) min", systemImage: "clock")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.accent)
                    .contentTransition(.numericText())
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    ForEach(sessions) { session in
                        HStack(spacing: Theme.Spacing.sm) {
                            let workout = CatalogConfig.workout(id: session.workoutID)
                            ArtCircle(name: workout?.art ?? Art.miraFront, size: Theme.Size.iconWell, tint: workout?.tint ?? .peach)
                            // The time goes under the name at large text sizes, so the name never
                            // breaks inside a word.
                            let layout = typeSize.isAccessibilitySize
                                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                                : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
                            layout {
                                Text(session.title)
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.ink)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text(TrainingStats.clock(session.seconds))
                                    .font(Theme.Typeface.caption.monospacedDigit())
                                    .foregroundStyle(Theme.muted)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                Text("Areas").font(Theme.Typeface.caption.weight(.semibold)).foregroundStyle(Theme.muted)
                WrapLayout(spacing: Theme.Spacing.xs) {
                    ForEach(areas) { area in
                        Pill(text: area.title, fill: Theme.accent, ink: Theme.onAccent)
                    }
                }
            }
        }
        .card()
    }
}
