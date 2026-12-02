import SwiftUI

/// The line above the week of moons: the streak in gold while one runs, otherwise "This week";
/// on the right how many of the seven nights reached the goal, or, before any did, what a full moon
/// means. Shorter forms take over when there is little room.
struct WeekMoonsTitle: View {
    let streak: Int
    let reachedNights: Int

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            if streak > 0 {
                ViewThatFits(in: .horizontal) {
                    Label("\(streak)-day streak", systemImage: "flame.fill")
                    Text("\(streak)-day streak")
                    Text("\(streak) days")
                }
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.gold)
            } else {
                Text("This week")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
            }
            Spacer(minLength: 0)
            ViewThatFits(in: .horizontal) {
                Text(reachedNights > 0 ? "\(reachedNights) of 7 nights at goal" : "A full moon is a reached goal")
                Text(reachedNights > 0 ? "\(reachedNights) of 7" : "Full moon: goal")
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.muted)
        }
        .monospacedDigit()
        .lineLimit(1)
        .frame(height: Theme.Size.weekTitle)
        .contentTransition(.opacity)
        .animation(Motion.step, value: streak)
        .animation(Motion.step, value: reachedNights)
    }
}
