import SwiftUI

/// "My program" on Home: the program's days as cards, the next one first, with Details.
struct ProgramStrip: View {
    let program: StretchProgram
    let completed: Set<Int>

    private var nextDay: Int {
        program.days.first { !completed.contains($0.number) }?.number ?? program.dayCount
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            NavigationLink(value: program) {
                SectionHeaderLabel(title: program.title, action: "Details")
            }
            .buttonStyle(PressStyle())
            Text("\(completed.count) of \(program.dayCount) days done")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            ScrollViewReader { proxy in
                ScrollView(.horizontal) {
                    LazyHStack(spacing: Theme.Spacing.sm) {
                        ForEach(program.days, id: \.number) { day in
                            if let item = day.stretchClass {
                                NavigationLink(value: DayRoute(programID: program.id, day: day.number)) {
                                    DayCard(day: day.number, item: item, isDone: completed.contains(day.number),
                                            isNext: day.number == nextDay)
                                }
                                .buttonStyle(PressStyle())
                                .id(day.number)
                            }
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
                .scrollIndicators(.hidden)
                .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
                .padding(.horizontal, -Theme.Spacing.gutter)
                .onAppear { proxy.scrollTo(nextDay, anchor: .leading) }
            }
        }
    }
}
