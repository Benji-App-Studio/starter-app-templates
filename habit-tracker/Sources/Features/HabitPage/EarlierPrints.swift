import SwiftUI

/// The prints this habit has on the wall, newest first.
struct EarlierPrints: View {
    let habit: Habit
    /// The day each print was finished.
    let days: [Day]

    var body: some View {
        if !days.isEmpty {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("On the wall")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                ScrollView(.horizontal) {
                    LazyHStack(spacing: Theme.Spacing.sm) {
                        ForEach(Array(days.enumerated().reversed()), id: \.offset) { index, day in
                            let print = FinishedSheet(habitID: habit.id, habitName: habit.name, sheet: habit.sheet(index), number: index + 1, day: day)
                            NavigationLink(value: Route.print(print)) {
                                PrintView(sheet: print.sheet, days: Double(PrintSheet.length))
                                    .padding(5)
                                    .sheetOfPaper()
                                    .frame(width: 108, height: 108)
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel("Print \(print.number), \(day.start.formatted(.dateTime.month(.wide).day()))")
                        }
                    }
                    .padding(.vertical, Theme.Spacing.xs)
                }
                .scrollIndicators(.hidden)
                .scrollClipDisabled()
            }
        }
    }
}
