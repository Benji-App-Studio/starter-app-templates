import SwiftData
import SwiftUI

/// The row under the sill. It changes with the day, and with a petal that is held up.
struct FlowerButtons: View {
    let diary: Diary
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(FlowerStage.self) private var stage
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var isEnding = false
    /// The day a period was started with one tap, for a few seconds: it can be taken back.
    @State private var justStarted: Day?

    private enum Row: Hashable { case day, started, first, still, period, soon, quiet, pregnant }

    private var row: Row {
        if stage.chosen != nil { return .day }
        if justStarted != nil, diary.book.isOnPeriod { return .started }
        if diary.asksIfStillOn { return .still }
        return switch diary.book.status {
        case .noDates: .first
        case .period: .period
        case .pregnant: .pregnant
        case .late, .dueToday: .soon
        case .waiting(let days): days <= 7 ? .soon : .quiet
        }
    }

    var body: some View {
        ZStack {
            content(row)
                .id(row)
                .transition(reduceMotion ? .opacity : .asymmetric(insertion: .offset(y: 26).combined(with: .opacity).animation(Motion.arrive.delay(0.1)), removal: .offset(y: 26).combined(with: .opacity).animation(.easeIn(duration: 0.14))))
        }
        .frame(minHeight: Theme.Size.button)
        .animation(Motion.arrive, value: row)
        .onChange(of: diary.book.current?.start) { old, new in
            // Also when it was started at the heart of the flower.
            guard let new, new == diary.today, model.runningStart == new, old != nil else { justStarted = nil; return }
            justStarted = new
        }
        .task(id: justStarted) {
            guard justStarted != nil else { return }
            try? await Task.sleep(for: .seconds(9))
            if !Task.isCancelled { justStarted = nil }
        }
        .confirmationDialog("When was the last day?", isPresented: $isEnding, titleVisibility: .visible) {
            Button("Today") { end(diary.today) }
            if let start = diary.book.current?.start, start < diary.today { Button("Yesterday") { end(diary.today - 1) } }
            Button("Another day") { navigator.sheet = .dates }
        }
    }

    @ViewBuilder private func content(_ row: Row) -> some View {
        switch row {
        case .day: dayRow
        case .started:
            ButtonPair {
                SideButton(title: "Undo", symbol: "arrow.uturn.backward") {
                    if let justStarted { PeriodKeeper.undoStart(justStarted, model: model, in: context) }
                }
                SideButton(title: "It was earlier", symbol: "calendar") { navigator.sheet = .dates }
            }
        case .first: MainButton(title: "Mark my last period", symbol: "calendar") { navigator.sheet = .dates }
        case .still:
            ButtonPair {
                MainButton(title: "Yes, still on") { PeriodKeeper.stillOn(diary, model: model, in: context) }
                SideButton(title: "It ended") { isEnding = true }
            }
        case .period:
            ButtonPair {
                MainButton(title: "Write today", symbol: "pencil") { write() }
                SideButton(title: "It ended") { isEnding = true }
            }
        case .soon:
            ButtonPair {
                MainButton(title: "Period started", symbol: "drop.fill") { start() }
                SideButton(title: "Write today") { write() }
            }
        case .quiet:
            ButtonPair {
                MainButton(title: "Write today", symbol: "pencil") { write() }
                if diary.canStartPeriod { SideButton(title: "Period started") { start() } } else { SideButton(title: "Bleeding", symbol: "drop") { write() } }
            }
        case .pregnant: MainButton(title: "Write today", symbol: "pencil") { write() }
        }
    }

    @ViewBuilder private var dayRow: some View {
        let chosen = stage.chosen ?? 0, day = FlowerDay(chosen, in: diary)
        HStack(spacing: Theme.Spacing.xs) {
            RoundButton(symbol: "chevron.left", name: "Day before") { stage.choose(max(0, chosen - 1)) }
                .disabled(chosen == 0).opacity(chosen == 0 ? 0.4 : 1)
            if let day, day.week == nil, day.day <= diary.today { MainButton(title: "Write", symbol: textSize.isAccessibilitySize ? nil : "pencil") { navigator.sheet = .day(day.day) } }
            SideButton(title: "Today") { stage.choose(nil) }
            RoundButton(symbol: "chevron.right", name: "Day after") { stage.choose(min(stage.petals.count - 1, chosen + 1)) }
                .disabled(chosen == stage.petals.count - 1).opacity(chosen == stage.petals.count - 1 ? 0.4 : 1)
        }
    }

    private func write() { navigator.sheet = .day(diary.today) }
    private func start() { PeriodKeeper.start(on: diary.today, diary, model: model, in: context) }
    private func end(_ day: Day) { PeriodKeeper.end(on: day, diary, model: model, in: context) }
}
