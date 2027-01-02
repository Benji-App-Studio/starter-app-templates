import SwiftUI

/// Any day at a tap. A colored mark says that something hangs there.
struct MonthSheet: View {
    let tasks: [PlannerTask]
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var month = Date.now
    let onPick: (Date) -> Void

    var body: some View {
        let index = DayIndex(tasks)
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                HStack {
                    Text(month.formatted(Date.FormatStyle(calendar: PlanDay.calendar).month(.wide).year()))
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    arrow("chevron.left", "Last month", -1)
                    arrow("chevron.right", "Next month", 1)
                    SheetCloseButton { dismiss() }
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: Theme.Spacing.xs) {
                    ForEach(Array(PlanDay.weekdaySymbols(firstWeekday: model.firstWeekday).enumerated()), id: \.offset) { _, name in
                        Text(name).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                    }
                    ForEach(Array(PlanDay.monthGrid(for: month, firstWeekday: model.firstWeekday).enumerated()), id: \.offset) { _, day in
                        if let day { cell(day, index.things(on: day)) } else { Color.clear.frame(height: 1) }
                    }
                }
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .card(padding: Theme.Spacing.sm)
                if model.selectedDay != model.today {
                    Button("Back to today") { pick(model.today) }
                        .font(Theme.Typeface.headline)
                        .frame(minHeight: Theme.Size.target)
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .presentationDetents([.fraction(0.72), .large])
        .onAppear { month = model.selectedDay }
    }

    private func pick(_ day: Date) {
        dismiss()
        onPick(day)
    }

    private func arrow(_ symbol: String, _ label: String, _ step: Int) -> some View {
        Button {
            month = PlanDay.calendar.date(byAdding: .month, value: step, to: month) ?? month
        } label: {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.target, height: Theme.Size.target)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    private func cell(_ day: Date, _ things: [PlannerTask]) -> some View {
        let isSelected = day == model.selectedDay
        return Button { pick(day) } label: {
            VStack(spacing: 3) {
                Text(PlanDay.calendar.component(.day, from: day).formatted())
                    .font(Theme.Typeface.callout.weight(day == model.today ? .bold : .regular).monospacedDigit())
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                HStack(spacing: 2) {
                    ForEach(things.prefix(3)) { thing in
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(isSelected ? Theme.onAccent : thing.color.color)
                            .frame(width: 6, height: 6)
                    }
                }
                .frame(height: 6)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
            .background { if isSelected { RoundedRectangle(cornerRadius: Theme.Radius.chip).fill(.tint) } }
            .overlay {
                if day == model.today, !isSelected {
                    RoundedRectangle(cornerRadius: Theme.Radius.chip).strokeBorder(.tint, lineWidth: 1.5)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.94))
        .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide).month().day())), \(LinePlan.countText(things))")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
