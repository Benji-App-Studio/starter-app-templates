import SwiftData
import SwiftUI

/// This week next to last week and the best week, for the habits that are marked for it. Pro.
struct OwnWeeks: View {
    let items: [ProgressItem]
    let today: Day

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context

    private var compared: [ProgressItem] { items.filter(\.habit.inGroup) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline) {
                Text("Against your own weeks")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: Theme.Spacing.xs)
                if model.entitled { chooser }
            }
            .frame(minHeight: Theme.Size.tapTarget)
            if !model.entitled {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("See this week next to your last week and your best one.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                    ProButton(title: "Open with Pro") { model.paywallRequest = .race }
                }
            } else if compared.isEmpty {
                Text("Choose a habit to compare.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            } else {
                ForEach(compared) { comparison($0) }
            }
        }
        .card()
    }

    private var chooser: some View {
        Menu {
            ForEach(items) { item in
                Button {
                    item.habit.inGroup.toggle()
                    HabitActions.save(context)
                } label: {
                    if item.habit.inGroup { Label(item.habit.name, systemImage: "checkmark") } else { Text(item.habit.name) }
                }
            }
        } label: {
            Text("Choose")
                .font(Theme.Typeface.label)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
        }
        .menuActionDismissBehavior(.disabled)
    }

    private func comparison(_ item: ProgressItem) -> some View {
        let start = today.startOfWeek
        return VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(item.habit.name)
                .font(Theme.Typeface.name)
                .foregroundStyle(Theme.ink)
            line("This week", StreakMath.doneCount(item.record, from: start, to: today), ink: item.habit.color.ink)
            line("Last week", StreakMath.doneCount(item.record, from: start - 7, to: start - 1), ink: Theme.ghost)
            line("Best week", StreakMath.bestWeek(item.record, today: today), ink: Theme.ghost)
        }
    }

    private func line(_ name: String, _ count: Int, ink: Color) -> some View {
        HStack(spacing: 5) {
            Text(name)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            ForEach(0..<7, id: \.self) { index in
                LevelDot(level: index < count ? 1 : nil, ink: ink, size: 18)
            }
            Text(count, format: .number)
                .font(Theme.Typeface.captionStrong)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .frame(minWidth: 20, alignment: .trailing)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue(count == 1 ? "1 day" : "\(count) days")
    }
}
