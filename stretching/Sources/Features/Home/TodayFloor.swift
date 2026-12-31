import SwiftUI

/// The words on the floor of the room on Home: a greeting, the class for now, and Start.
struct TodayFloor: View {
    let plan: TodayPlan
    let hour: RoomHour
    let onStart: () -> Void
    let onOther: () -> Void
    @Environment(AppModel.self) private var model

    private var greeting: String {
        if plan.hasStretched { return plan.day == nil ? "You stretched today. One more?" : "Your next day is open" }
        return model.initials.isEmpty ? hour.greeting : "\(hour.greeting), \(model.displayName)"
    }

    private var details: String {
        let minutes = "\(plan.item.minutes(at: model.level)) min"
        if let program = plan.program, let day = plan.day { return "\(minutes) · Day \(day) of \(program.title)" }
        return "\(minutes) · \(plan.item.focus.title)"
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            NavigationLink(value: ClassRoute(classID: plan.item.id, programID: plan.program?.id, day: plan.day, source: "today")) {
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(greeting)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(hour.secondary)
                    Text(plan.item.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(hour.ink)
                    HStack(spacing: Theme.Spacing.xxs) {
                        Text(details)
                        Image(systemName: "chevron.right").font(.caption.weight(.bold)).accessibilityHidden(true)
                    }
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(hour.secondary)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .contentShape(.rect)
                // They are large already, and Start must stay in sight.
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("Shows the poses of this class")

            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.sm) { buttons }
                VStack(spacing: Theme.Spacing.sm) { buttons }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }

    @ViewBuilder private var buttons: some View {
        Button(action: onStart) {
            Label("Start", systemImage: "play.fill")
                .foregroundStyle(hour.onButton)
                .floorButton(fill: hour.button)
        }
        .buttonStyle(PressStyle())
        Button(action: onOther) {
            Text("Something else")
                .foregroundStyle(hour.ink)
                .floorButton(fill: hour.ink.opacity(0.14))
        }
        .buttonStyle(PressStyle())
    }
}

private extension View {
    func floorButton(fill: Color) -> some View {
        self
            .font(.headline)
            .lineLimit(1)
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(minHeight: Theme.Size.primaryButton)
            .frame(minWidth: 130)
            .background(fill, in: .capsule)
            .contentShape(.capsule)
    }
}
