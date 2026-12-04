import SwiftUI

/// START FAST and GOAL: when the running fast started (tap to edit) and when it reaches its goal.
/// Before a fast, the usual start time and the goal from it.
struct FastTimesCard: View {
    let fast: Fast?
    let plan: FastingProtocol
    let startHour: Int
    let startMinute: Int
    let onEditStart: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var start: Date {
        fast?.startedAt ?? FastCalendar.nextOccurrence(hour: startHour, minute: startMinute, after: .now)
    }

    private var goal: Date {
        fast?.goalDate ?? start.addingTimeInterval(TimeInterval(plan.fastHours) * 3600)
    }

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs)) : AnyLayout(HStackLayout(spacing: 0))
        layout {
            Button(action: onEditStart) {
                column(fast == nil ? "NEXT START" : "STARTED", start, editable: fast != nil)
            }
            .buttonStyle(PressStyle())
            .disabled(fast == nil)
            if stacked { Divider() } else { Divider().frame(height: 40) }
            column("GOAL", goal, editable: false)
        }
        .card(padding: Theme.Spacing.sm)
    }

    private func column(_ label: String, _ date: Date, editable: Bool) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(label).font(Theme.Typeface.badge).foregroundStyle(Theme.muted)
            HStack(spacing: Theme.Spacing.xxs) {
                Text("\(FastFormat.day(date, now: .now)), \(FastFormat.time(date))")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                if editable {
                    Image(systemName: "pencil").font(.caption).foregroundStyle(Theme.accent)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityHint(editable ? "Edit the start time" : "")
    }
}
