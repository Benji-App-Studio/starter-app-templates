import SwiftData
import SwiftUI

/// The app: three pages side by side, the tab bar over them, and the food search that every "add" opens.
struct MainView: View {
    /// Which meal of which day the search adds to.
    struct Adding: Identifiable {
        let meal: Meal
        let day: Int
        var id: String { "\(day)-\(meal.rawValue)" }
    }

    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tab = AppTab.today
    @State private var visited: Set<AppTab> = [.today]
    @State private var day: Int?
    @State private var adding: Adding?
    @State private var hasArrived = false
    /// A phone with a home button has no room of its own below the tab bar.
    @State private var hasHomeButton = false

    private var shownDay: Int { day ?? model.today }

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.page.ignoresSafeArea()
            ForEach(AppTab.allCases) { page in
                if visited.contains(page) {
                    content(page)
                        .modifier(TabPlace(place: (page.rawValue - tab.rawValue).signum()))
                        .transition(.identity)
                }
            }
            .environment(\.tabBarRoom, TabBar.height)
            TabBar(selection: $tab, onAdd: add)
                .padding(.top, 30)
                .padding(.bottom, hasHomeButton ? Theme.Spacing.xs : 0)
                .background { PageFade().ignoresSafeArea() }
                .offset(y: hasArrived || reduceMotion ? 0 : 140)
        }
        .ignoresSafeArea(.keyboard)
        .onGeometryChange(for: Bool.self) { $0.safeAreaInsets.bottom == 0 } action: { hasHomeButton = $0 }
        .background { RemindersKeeper(today: model.today) }
        .sheet(item: $adding) { AddFoodSheet(meal: $0.meal, day: $0.day) }
        .onChange(of: tab) { _, next in visited.insert(next) }
        // A new day starts on its own page, also when the app stayed open over midnight.
        .onChange(of: model.today) { day = nil }
        .onAppear {
            withAnimation(Motion.reduced(Motion.table, reduceMotion).delay(0.1)) { hasArrived = true }
            guard let meal = model.pendingMeal else { return }
            model.pendingMeal = nil
            adding = Adding(meal: meal, day: model.today)
        }
        .task {
            // The other pages are built beside the screen once the first one stands, so they slide in whole.
            try? await Task.sleep(for: .seconds(0.9))
            visited = Set(AppTab.allCases)
        }
    }

    @ViewBuilder private func content(_ page: AppTab) -> some View {
        switch page {
        case .today:
            TodayView(day: shownDay, isHeld: adding != nil, onDay: { day = $0 == model.today ? nil : $0 }, onAdd: { adding = Adding(meal: $0, day: shownDay) })
        case .coach: CoachView(today: model.today)
        case .me: MeView(today: model.today)
        }
    }

    private func add() {
        let target = tab == .today ? shownDay : model.today
        adding = Adding(meal: target == model.today ? Meal.forTime(.now) : .breakfast, day: target)
    }
}
