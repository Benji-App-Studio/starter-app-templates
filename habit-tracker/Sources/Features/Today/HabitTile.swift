import SwiftUI

/// One habit on Today: its sheet with the round button on it, then its name and how the day stands.
struct HabitTile: View {
    let habit: Habit
    let record: HabitRecord
    let day: Day
    /// The full print it shows while it comes over from the price page; then the ink lifts off.
    var isArriving = false
    let open: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    private var press: PressState {
        PressState(habit: habit, record: record, day: day, today: model.today, held: model.held(habit.id))
    }

    private var status: String {
        if habit.isSkipped(on: day) { return "Skipped" }
        guard habit.isMet(on: day) else { return habit.progressText(on: day) }
        let run = StreakMath.stats(for: record, today: model.today).currentStreak
        return day == model.today && run > 1 ? "Done, \(run.formatted()) in a row" : "Done"
    }

    var body: some View {
        let isWide = typeSize.isAccessibilitySize
        let layout = isWide
            ? AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.md))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
        layout {
            picture
                .frame(maxWidth: isWide ? 132 : .infinity)
            Button(action: open) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(habit.name)
                        .font(Theme.Typeface.name)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(isWide ? 3 : 2)
                    Text(status)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(isWide ? 2 : 1)
                        .minimumScaleFactor(0.85)
                        .contentTransition(.numericText())
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(habit.name)
            .accessibilityValue("\(status). \(press.spoken)")
            .accessibilityHint("Opens the habit")
        }
        .padding(Theme.Size.margin)
        .padding(.bottom, Theme.Spacing.xxs)
        .frame(maxHeight: .infinity, alignment: .top)
        .sheetOfPaper()
    }

    private var picture: some View {
        let press = press
        return PressView(sheet: press.sheet, days: isArriving ? Double(PrintSheet.length) : press.days, scene: day.number)
            .opacity(habit.isSkipped(on: day) ? Theme.Opacity.skipped : 1)
            .contentShape(.rect)
            .onTapGesture(perform: open)
            .overlay(alignment: .bottomLeading) {
                Text(press.tag)
                    .font(Theme.Typeface.micro)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Theme.paper, in: .capsule)
                    .padding(5)
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .bottomTrailing) {
                LogButton(habit: habit, day: day)
                    .disabled(habit.isSkipped(on: day))
            }
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { model.places.habits[habit.id] = $0 }
    }
}
