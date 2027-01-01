import SwiftData
import SwiftUI

/// The open day of a habit: how much is done, less and more, the exact amount, and a memo.
struct DayPanel: View {
    let habit: Habit
    let day: Day
    let backToToday: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @State private var isTyping = false
    @State private var memo: MemoAsk?

    private var value: Int { habit.value(on: day) }
    private var isSkipped: Bool { habit.isSkipped(on: day) }
    private var isMet: Bool { habit.isMet(on: day) }

    /// A plain yes or no needs no counting.
    private var isPlain: Bool { habit.goal == 1 && habit.unit.isEmpty && habit.kind == .build }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text(day == model.today ? "Today" : day.start.formatted(.dateTime.weekday(.wide).month().day()))
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                if day != model.today {
                    Button("Back to today", action: backToToday)
                        .font(Theme.Typeface.label)
                        .frame(minHeight: Theme.Size.tapTarget)
                }
            }
            .frame(minHeight: Theme.Size.tapTarget)
            if isSkipped {
                Text("Skipped. It does not count as missed.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
            } else {
                amount
            }
            Divider().overlay(Theme.hairline)
            memoRow
        }
        .card()
        .sheet(isPresented: $isTyping) {
            AmountKeypad(habit: habit, day: day)
        }
        .sheet(item: $memo) { MemoSheet(ask: $0) }
    }

    private var amount: some View {
        HStack(spacing: Theme.Spacing.md) {
            if isPlain {
                Text(isMet ? "Done" : "Not done yet")
                    .font(Theme.Typeface.numeral)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Button { isTyping = true } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(value, format: .number)
                            .font(Theme.Typeface.poster)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText(value: Double(value)))
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                        Text(target)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Amount")
                .accessibilityValue(habit.progressText(on: day))
                .accessibilityHint("Opens the keypad")
                step("minus", label: "One less", by: -1).disabled(value == 0)
                step("plus", label: "One more", by: 1)
            }
            LogButton(habit: habit, day: day, size: 56, isWhole: true)
        }
        .animation(Motion.quick, value: value)
    }

    private var target: String {
        let unit = habit.unit.isEmpty ? "" : " \(habit.unit)"
        return habit.kind == .quit ? "at most \(habit.goal.formatted())\(unit)" : "of \(habit.goal.formatted())\(unit)"
    }

    private func step(_ symbol: String, label: String, by delta: Int) -> some View {
        Button {
            HabitLog.set(value + delta, for: habit, on: day, model: model, in: context)
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(Theme.sunken, in: .circle)
        }
        .buttonStyle(PressStyle(depth: 0.88))
        .accessibilityLabel(label)
    }

    private var memoRow: some View {
        let text = habit.completion(on: day)?.memo ?? ""
        return Button { memo = MemoAsk(habit: habit, day: day) } label: {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                Image(systemName: "square.and.pencil")
                    .foregroundStyle(Theme.secondary)
                Text(text.isEmpty ? "Write a memo" : text)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(text.isEmpty ? Theme.secondary : Theme.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .frame(minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(text.isEmpty ? "Write a memo" : "Memo: \(text)")
    }
}
