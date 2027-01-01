import SwiftData
import SwiftUI

/// The app after the first run. The four tabs lie next to each other like one long strip of paper;
/// Dot rolls along the bar and the strip moves with it. Each tab keeps its place and its pages.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(filter: #Predicate<Habit> { !$0.isArchived }) private var active: [Habit]
    @State private var tab: AppTab = .today
    @State private var visited: Set<AppTab> = [.today]
    @State private var paths = TabPaths()
    @State private var addingHabit = false
    /// The bar steps aside while someone types, as a system tab bar does.
    @State private var keyboardUp = false

    private var barHidden: Bool { keyboardUp || !paths[tab].isEmpty }

    var body: some View {
        ZStack(alignment: .bottom) {
            ForEach(AppTab.allCases) { item in
                if visited.contains(item) {
                    page(item)
                        .modifier(Strip(away: item.rawValue - tab.rawValue))
                        .allowsHitTesting(item == tab)
                        .accessibilityHidden(item != tab || model.finished != nil)
                }
            }
            if !barHidden {
                // Rows go under this edge before they reach the bar.
                LinearGradient(colors: [Theme.background.opacity(0), Theme.background], startPoint: .top, endPoint: .center)
                    .frame(height: 130)
                    .ignoresSafeArea(edges: .bottom)
                    .allowsHitTesting(false)
                TabBar(selection: tab, select: select)
                    .accessibilityHidden(model.finished != nil)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .offset(y: 40)))
            }
            if let finished = model.finished {
                FinishedView(print: finished)
                    .id(finished.id)
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .animation(Motion.unlessReduced(Motion.step, reduceMotion), value: barHidden)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in keyboardUp = true }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in keyboardUp = false }
        .onChange(of: model.dataGeneration) { paths = TabPaths() }
        .fullScreenCover(isPresented: $addingHabit) { NewHabitView() }
        .sheet(isPresented: Binding(isPresented: model.memoAsk != nil && model.finished == nil) { model.memoAsk = nil }) {
            if let ask = model.memoAsk { MemoSheet(ask: ask) }
        }
        .sensoryFeedback(.selection, trigger: tab)
    }

    @ViewBuilder
    private func page(_ item: AppTab) -> some View {
        switch item {
        case .today: TodayView(path: $paths[item], addHabit: addHabit)
        case .wall: WallView(path: $paths[item], openToday: { select(.today) })
        case .progress: ProgressPage(path: $paths[item])
        case .you: YouView(path: $paths[item])
        }
    }

    private func select(_ next: AppTab) {
        visited.insert(next)
        withAnimation(Motion.unlessReduced(Motion.roll, reduceMotion)) { tab = next }
    }

    private func addHabit() {
        if model.canAddHabit(activeCount: active.count) {
            addingHabit = true
        } else {
            model.paywallRequest = .moreHabits
        }
    }
}

/// Puts a tab as many screens to the side as it is away from the open one.
private struct Strip: ViewModifier {
    let away: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            content.opacity(away == 0 ? 1 : 0)
        } else {
            content.visualEffect { [away] view, proxy in
                view.offset(x: CGFloat(away) * proxy.size.width)
            }
        }
    }
}
