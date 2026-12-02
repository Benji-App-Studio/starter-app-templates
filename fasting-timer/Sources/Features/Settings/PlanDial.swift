import SwiftUI

/// The plan drawn in full: the 24-hour dial beside the two windows of the day in words, stacked
/// when the row is too narrow (small phones, large text). It moves when the plan or the start time
/// changes.
struct PlanDial: View {
    let plan: FastingProtocol
    let startHour: Int
    let startMinute: Int

    private var start: Date { FastCalendar.time(hour: startHour, minute: startMinute) }
    private var eatingStarts: Date { start.addingTimeInterval(TimeInterval(plan.fastHours) * 3600) }
    private var nextStart: Date { start.addingTimeInterval(24 * 3600) }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.lg) {
                PlanDialRing(plan: plan, startHour: startHour, startMinute: startMinute)
                PlanWindows(plan: plan, start: start)
                    .fixedSize()
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                PlanDialRing(plan: plan, startHour: startHour, startMinute: startMinute)
                PlanWindows(plan: plan, start: start)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Your day on the \(plan.id) plan")
        .accessibilityValue("Fasting \(FastFormat.time(start)) to \(FastFormat.time(eatingStarts)), eating \(FastFormat.time(eatingStarts)) to \(FastFormat.time(nextStart))")
    }
}
