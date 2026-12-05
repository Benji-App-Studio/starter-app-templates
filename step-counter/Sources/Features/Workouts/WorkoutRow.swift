import SwiftUI

struct WorkoutRow: View {
    @Environment(Profile.self) private var profile
    let workout: WorkoutRecord

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: workout.kind.symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 44, height: 44)
                .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.control))
            VStack(alignment: .leading, spacing: 2) {
                Text(workout.kind.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(workout.start.formatted(.dateTime.weekday(.abbreviated).day().month().hour().minute()))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            VStack(alignment: .trailing, spacing: 2) {
                Text(Formats.distanceWithUnit(workout.distance, units: profile.units))
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                Text(Formats.clock(workout.duration))
                    .font(Theme.Typeface.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.secondary)
            }
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
