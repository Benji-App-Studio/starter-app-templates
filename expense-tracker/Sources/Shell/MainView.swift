import SwiftData
import SwiftUI

/// The app after the first run. The four tabs lie next to each other like one long strip of paper, and
/// each keeps its place and its pages. The entry editor and the page of a new period open from here.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tab: AppTab = .envelopes
    @State private var visited: Set<AppTab> = [.envelopes]
    @State private var paths = TabPaths()
    @State private var fillsAgain = false
    /// The bar steps aside while someone types, as a system tab bar does.
    @State private var keyboardUp = false

    private var barHidden: Bool { keyboardUp || !paths[tab].isEmpty }

    var body: some View {
        @Bindable var model = model
        ZStack(alignment: .bottom) {
            ForEach(AppTab.allCases) { item in
                if visited.contains(item) {
                    page(item)
                        .modifier(Strip(away: item.rawValue - tab.rawValue))
                        .allowsHitTesting(item == tab)
                        .accessibilityHidden(item != tab || fillsAgain)
                }
            }
            if !barHidden {
                // Rows go under this edge before they reach the bar.
                LinearGradient(colors: [Theme.paper.opacity(0), Theme.paper], startPoint: .top, endPoint: .center)
                    .frame(height: 130)
                    .ignoresSafeArea(edges: .bottom)
                    .allowsHitTesting(false)
                TabBar(selection: tab, select: select, add: { model.entrySheet = .new(.expense) })
                    .accessibilityHidden(fillsAgain)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .offset(y: 40)))
            }
            if fillsAgain {
                NewPeriodPage { withAnimation(Motion.unlessReduced(Motion.page, reduceMotion)) { fillsAgain = false } }
                    .shadow(color: Theme.shadow, radius: 18, y: -4)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .offset(y: 60)))
                    .zIndex(1)
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .animation(Motion.unlessReduced(Motion.step, reduceMotion), value: barHidden)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in keyboardUp = true }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in keyboardUp = false }
        .onChange(of: model.dataGeneration) { paths = TabPaths() }
        .onChange(of: model.today, initial: true) {
            LedgerStore.catchUpRepeats(context, paidByDefault: model.paidByDefault)
            if model.enterPeriod(), LedgerStore.hasEnvelopes(context) {
                withAnimation(Motion.unlessReduced(Motion.page, reduceMotion)) { fillsAgain = true }
            }
        }
        .sheet(item: $model.entrySheet) { EntryEditor(sheet: $0, notesFly: tab == .envelopes) }
        .sensoryFeedback(.selection, trigger: tab) { _, _ in model.haptics }
    }

    @ViewBuilder
    private func page(_ item: AppTab) -> some View {
        switch item {
        case .envelopes: HomeView(path: $paths[item])
        case .activity: ActivityView()
        case .insights: InsightsView()
        case .accounts: AccountsView(path: $paths[item])
        }
    }

    private func select(_ next: AppTab) {
        // The tabs in between pass by on the way, so they have to be there.
        visited.formUnion(AppTab.allCases.filter { ($0.rawValue - tab.rawValue) * ($0.rawValue - next.rawValue) <= 0 })
        withAnimation(Motion.unlessReduced(Motion.page, reduceMotion)) { tab = next }
    }
}

/// Puts a tab as many screens to the side as it is away from the open one.
private struct Strip: ViewModifier {
    let away: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            content.compositingGroup().opacity(away == 0 ? 1 : 0)
        } else {
            content.visualEffect { [away] view, proxy in
                view.offset(x: CGFloat(away) * proxy.size.width)
            }
        }
    }
}
