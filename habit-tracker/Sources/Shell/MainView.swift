import SwiftData
import SwiftUI
import UIKit

/// The app after onboarding: one tab at a time and the icon-only tab bar, which steps aside while a
/// habit page is open. Tapping Home while it is selected adds a habit, as its pink + shows.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Query(filter: #Predicate<Habit> { !$0.isArchived }) private var active: [Habit]
    @State private var tab: AppTab = .home
    @State private var addingHabit = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The tab bar and smiley step aside while typing, as a system tab bar does.
    @State private var keyboardUp = false

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch tab {
                case .home: HomeView(addHabit: addHabit)
                case .stats: StatsView()
                case .group: GroupView()
                case .report: ReportView()
                case .me: MeView()
                }
            }
            .frame(maxHeight: .infinity)
            if !keyboardUp && !(tab == .home && model.pageOpen) {
                TabBar(selection: tab, select: select)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(Motion.unlessReduced(Motion.step, reduceMotion), value: model.pageOpen)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            keyboardUp = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            keyboardUp = false
        }
        .fullScreenCover(isPresented: $addingHabit) {
            NewHabitView()
        }
        .sensoryFeedback(.selection, trigger: tab)
    }

    private func select(_ next: AppTab) {
        if next == .home, tab == .home {
            addHabit()
        } else {
            tab = next
        }
    }

    private func addHabit() {
        model.tipDone = true
        if model.canAddHabit(activeCount: active.count) {
            addingHabit = true
        } else {
            model.paywallRequest = true
        }
    }
}
