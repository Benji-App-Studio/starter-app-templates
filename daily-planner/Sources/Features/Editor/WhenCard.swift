import SwiftUI

/// The day, the time and the length, or no time at all.
struct WhenCard: View {
    @Binding var draft: TaskDraft
    let tasks: [PlannerTask]
    let editing: UUID?
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            FlowLayout {
                chip("Today", draft.day == model.today && !draft.inBasket) { set(model.today) }
                chip("Tomorrow", draft.day == tomorrow && !draft.inBasket) { set(tomorrow) }
                chip("No time yet", draft.inBasket) { withAnimation(Motion.step) { draft.inBasket = true } }
            }
            if !draft.inBasket {
                DatePicker("Day", selection: Binding(get: { draft.day }, set: { draft.day = PlanDay.start($0) }), displayedComponents: .date)
                DatePicker("Starts", selection: start, displayedComponents: .hourAndMinute)
                if let free { suggestion(free) }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Stepper(value: $draft.duration, in: 5...720, step: 5) {
                    HStack {
                        Text("Takes")
                        Spacer(minLength: Theme.Spacing.xs)
                        Text(DurationText.long(draft.duration)).monospacedDigit().foregroundStyle(Theme.secondary)
                    }
                }
                FlowLayout {
                    ForEach([15, 30, 45, 60, 90, 120], id: \.self) { minutes in
                        chip(DurationText.long(minutes), draft.duration == minutes) { draft.duration = minutes }
                    }
                }
            }
        }
        .font(Theme.Typeface.body)
        .foregroundStyle(Theme.ink)
        .tint(draft.color.color)
        .card()
    }

    private var tomorrow: Date { PlanDay.adding(1, to: model.today) }

    private func set(_ day: Date) {
        withAnimation(Motion.step) {
            draft.day = day
            draft.inBasket = false
        }
    }

    private var start: Binding<Date> {
        Binding(get: { TimeText.date(draft.startMinute) },
                set: { draft.startMinute = PlanDay.lineMinute(PlanDay.minuteOfDay($0), bed: model.bedMinute) })
    }

    /// Something else hangs at this time: say so, and offer the next free place.
    private var free: (clash: String, minute: Int?)? {
        let others = LinePlan.things(tasks, on: draft.day).filter { $0.id != editing && !$0.isDone(on: draft.day) }
        guard let clash = others.first(where: { $0.startMinute < draft.startMinute + draft.duration && $0.endMinute > draft.startMinute }) else { return nil }
        let ends = LinePlan.ends(tasks, on: draft.day, wake: model.wakeMinute, bed: model.bedMinute)
        return (clash.title, LinePlan.firstFree(draft.duration, in: others, after: draft.startMinute, bed: ends.bed))
    }

    private func suggestion(_ free: (clash: String, minute: Int?)) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label("\(free.clash) hangs at this time", systemImage: "square.on.square")
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
            if let minute = free.minute {
                chip("Next free: \(TimeText.clock(minute))", false) { withAnimation(Motion.step) { draft.startMinute = minute } }
            }
        }
    }

    private func chip(_ title: String, _ isSelected: Bool, action: @escaping () -> Void) -> some View {
        ChoiceChip(title: title, isSelected: isSelected, color: draft.color.color, action: action)
    }
}
