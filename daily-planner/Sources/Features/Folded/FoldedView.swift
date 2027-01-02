import SwiftData
import SwiftUI

/// The shelf: everything that was done, folded and piled up, one shelf for each week.
struct FoldedView: View {
    @Environment(AppModel.self) private var model
    @Query private var tasks: [PlannerTask]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var namespace
    @State private var picked: Date?

    var body: some View {
        let piles = Piles(tasks)
        // The newest pile lies open until another one is tapped, so it is plain that they open.
        let open = picked.flatMap { piles.on($0).isEmpty ? nil : $0 } ?? piles.lastKey.flatMap(PlanDay.date(key:))
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: Theme.Spacing.md) {
                    PageHeader(title: "Folded", text: piles.total == 0 ? "What you finish is folded and goes on this shelf."
                               : piles.total == 1 ? "One thing done so far." : "\(piles.total) things done so far.")
                    ForEach(weeks(piles), id: \.self) { start in
                        let days = PlanDay.week(containing: start, firstWeekday: model.firstWeekday)
                        WeekShelf(days: days, piles: piles, today: model.today, picked: open) { day in
                            withAnimation(Motion.step) { picked = day }
                        }
                        if let open, days.contains(open) { list(piles.on(open), day: open) }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .thingPage(tab: .folded, namespace: namespace)
        }
    }

    /// This week, and each older week back to the first thing done, a year at most.
    private func weeks(_ piles: Piles) -> [Date] {
        let this = PlanDay.week(containing: model.today, firstWeekday: model.firstWeekday)[0]
        guard let first = piles.firstKey.flatMap(PlanDay.date(key:)) else { return [this] }
        let back = max(0, PlanDay.distance(from: first, to: this) + 6) / 7
        return (0...min(back, 52)).map { PlanDay.adding(-7 * $0, to: this) }
            .filter { start in start == this || piles.count(PlanDay.week(containing: start, firstWeekday: model.firstWeekday)) > 0 }
    }

    private func list(_ pieces: [Piles.Piece], day: Date) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(TimeText.day(day, today: model.today)).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
            ForEach(pieces) { piece in
                Button { model.opened = ThingRoute(task: piece.task, day: piece.task.isInBasket ? nil : day, tab: .folded) } label: {
                    HStack(spacing: Theme.Spacing.sm) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(piece.task.color.cloth)
                            .strokeBorder(piece.task.color.color, lineWidth: 1.5)
                            .frame(width: 26, height: 14)
                            .accessibilityHidden(true)
                        Text(piece.task.title).foregroundStyle(Theme.ink).multilineTextAlignment(.leading)
                        Spacer(minLength: Theme.Spacing.xs)
                        if !piece.task.isInBasket {
                            Text(TimeText.clock(piece.task.startMinute)).monospacedDigit().foregroundStyle(Theme.secondary)
                        }
                    }
                    .font(Theme.Typeface.callout)
                    .frame(minHeight: Theme.Size.target)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .matchedTransitionSource(id: piece.task.id, in: namespace)
            }
        }
        .card()
        .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
    }
}
