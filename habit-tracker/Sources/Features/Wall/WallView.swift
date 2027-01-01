import SwiftData
import SwiftUI

/// Every finished print, newest first, and the sheets that come next. Prints are counted from the
/// days in the log, so they are always true.
struct WallView: View {
    @Binding var path: [Route]
    let openToday: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]
    @Namespace private var prints

    private struct Next: Identifiable {
        let habit: Habit
        let press: PressState
        var id: UUID { habit.id }
        var left: Int { Int((Double(PrintSheet.length) - press.days - 0.0001).rounded(.up)) }
    }

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: typeSize.isAccessibilitySize ? 150 : 98), spacing: Theme.Spacing.md, alignment: .top)]
    }

    var body: some View {
        let today = model.today
        let records = habits.map { ($0, $0.record(today: today)) }
        let finished = records.flatMap { habit, record in
            InkMath.finishDays(record).enumerated().map { index, day in
                FinishedSheet(habitID: habit.id, habitName: habit.name, sheet: habit.sheet(index), number: index + 1, day: day)
            }
        }
        .filter { $0.id != model.finished?.id }
        .sorted { $0.day > $1.day }
        let next = records.filter { !$0.0.isArchived }
            .map { Next(habit: $0, press: PressState(habit: $0, record: $1, day: today, today: today)) }
            .filter { $0.press.days > 0 }
            .sorted { $0.press.days > $1.press.days }
            .prefix(3)
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    ScreenHeader(title: "Wall", message: message(finished.count)) { EmptyView() }
                    if finished.isEmpty { empty } else { wall(finished) }
                    if !next.isEmpty { coming(Array(next)) }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Size.barRoom)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .routes(in: prints)
        }
    }

    private func message(_ count: Int) -> String {
        switch count {
        case 0: "Finished prints hang here"
        case 1: "One finished print"
        default: "\(count.formatted()) finished prints"
        }
    }

    private func wall(_ finished: [FinishedSheet]) -> some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.lg) {
            ForEach(finished) { print in
                let route = Route.print(print)
                Button { path.append(route) } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        PrintView(sheet: print.sheet, days: Double(PrintSheet.length))
                            .padding(5)
                            .sheetOfPaper()
                            .matchedTransitionSource(id: route, in: prints)
                            // No two sheets on a wall hang quite the same.
                            .rotationEffect(.degrees(Double(print.sheet.layout.rawValue % 5) * 0.7 - 1.4))
                        Text(print.habitName)
                            .font(Theme.Typeface.captionStrong)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                        Text("Print \(print.number)")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .padding(.top, -6)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("\(print.habitName), print \(print.number)")
                .accessibilityValue(print.day.start.formatted(.dateTime.month(.wide).day().year()))
            }
        }
    }

    /// Three empty places, the middle one larger, as before the first picture goes up.
    private var empty: some View {
        VStack(spacing: Theme.Spacing.xl) {
            HStack(alignment: .center, spacing: Theme.Spacing.md) {
                place(72)
                ZStack(alignment: .bottom) {
                    place(136)
                    DotView(mood: .curious, size: 92).offset(y: 10)
                }
                place(72)
            }
            .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xxs) {
                Text("Room for your first print")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                Text("\(PrintSheet.length) days of one habit make a print. Days you miss take nothing away.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
            PrimaryButton(title: "Go to Today", action: openToday)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Spacing.xl)
    }

    private func place(_ side: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: Theme.Radius.sheet)
            .strokeBorder(Theme.ghost, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [1, 6]))
            .frame(width: side, height: side)
    }

    private func coming(_ next: [Next]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Next up")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Theme.Spacing.md) {
                ForEach(next) { item in
                    Button { path.append(.habit(item.habit)) } label: {
                        HStack(spacing: Theme.Spacing.md) {
                            PrintView(sheet: item.press.sheet, days: item.press.days)
                                .frame(width: 76)
                                .matchedTransitionSource(id: Route.habit(item.habit), in: prints)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.habit.name)
                                    .font(Theme.Typeface.name)
                                    .foregroundStyle(Theme.ink)
                                    .lineLimit(2)
                                Text(item.left == 1 ? "One more day" : "\(item.left) more days")
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.secondary)
                            }
                            .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityElement(children: .combine)
                }
            }
            .card(padding: Theme.Spacing.sm)
        }
    }
}
