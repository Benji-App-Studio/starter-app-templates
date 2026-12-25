import SwiftUI

/// A card on My Plan: "Workout N" over the routine's name and length. The next one is the accent card
/// with START; a done one carries a check and shows the workout that was logged for it; an upcoming
/// one opens its routine.
struct PlanNodeCard: View {
    let stop: PlanStop
    let minutes: Int
    let onStart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Workout \(stop.number)")
                .font(Theme.Typeface.heading)
                .foregroundStyle(stop.state == .upcoming ? Theme.muted : Theme.ink)
            if stop.state == .next {
                Button(action: onStart) { face }
                    .buttonStyle(RaisedButtonStyle())
                    .accessibilityLabel("Start \(stop.routine.name), workout \(stop.number)")
            } else if stop.state == .done {
                // Not a link: what was logged can be another routine than the one planned here.
                Button(action: {}) { face }
                    .buttonStyle(RaisedButtonStyle(face: Theme.surface, lip: Theme.hairline))
                    .allowsHitTesting(false)
                    .accessibilityRepresentation { Text("Workout \(stop.number), \(stop.title), done") }
            } else {
                NavigationLink(value: RoutineRoute.edit(stop.routine)) { face }
                    .buttonStyle(RaisedButtonStyle(face: Theme.surface, lip: Theme.hairline))
                    .accessibilityLabel("Workout \(stop.number), \(stop.routine.name)")
                    .accessibilityHint("Opens the routine")
            }
        }
    }

    /// A done stop reads what was logged; the others read the plan.
    private var detail: String {
        if let logged = stop.logged {
            return "\(Formats.duration(logged.duration)) · \(Formats.count(logged.completedSets.count, "set")) logged"
        }
        return "\(minutes) minutes · \(Formats.count(stop.routine.setCount, "set"))"
    }

    private var face: some View {
        let isNext = stop.state == .next
        return HStack(spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                Text(stop.title)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(isNext ? Theme.onAccent : Theme.ink)
                    .lineLimit(2)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(isNext ? Theme.onAccent : Theme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.label)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            switch stop.state {
            case .next:
                Text("Start")
                    .textCase(.uppercase)
                    .font(Theme.Typeface.button)
                    .foregroundStyle(Theme.accent)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .frame(minHeight: Theme.Size.tapTarget - Theme.Size.buttonLip)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.button))
            case .done:
                Image(systemName: "checkmark.circle.fill")
                    .font(Theme.Icon.large)
                    .foregroundStyle(Theme.success)
                    .accessibilityHidden(true)
            case .upcoming:
                Image(systemName: "chevron.right")
                    .font(Theme.Icon.chevron)
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.md)
        .contentShape(.rect)
    }
}
