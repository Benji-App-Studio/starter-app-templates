import SwiftUI

/// An event in the day's list: its symbol, title, time and repeat, and a bell when it notifies.
struct EventRow: View {
    let event: CareEvent
    let day: Date

    private var kind: CareEventKind { CareEventKind(rawValue: event.kind) ?? .custom }
    private var repeats: EventRepeat { EventRepeat(rawValue: event.repeats) ?? .none }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: kind == .custom ? "star" : kind.symbol)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(Theme.accentSoft, in: .circle)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(event.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(repeats == .none ? EventSchedule.time(of: event, on: day).formatted(date: .omitted, time: .shortened)
                     : "\(EventSchedule.time(of: event, on: day).formatted(date: .omitted, time: .shortened)) · \(repeats.title)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if event.notifyMinutes != nil {
                Image(systemName: "bell.fill")
                    .foregroundStyle(Theme.caramel)
                    .accessibilityLabel("Notification on")
            }
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .contentShape(.rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
    }
}
