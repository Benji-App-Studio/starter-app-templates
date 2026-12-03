import SwiftData
import SwiftUI
import UIKit

/// The app after onboarding: one tab at a time, the icon-only tab bar, and the floating mood
/// smiley. Tapping Home while it is selected adds a habit, as its pink + shows.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Query(filter: #Predicate<Habit> { !$0.isArchived }) private var active: [Habit]
    @State private var tab: AppTab = .home
    @State private var addingHabit = false
    @State private var loggingMood = false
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
            if !keyboardUp {
                TabBar(selection: tab, select: select)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if !keyboardUp {
                MoodButton { loggingMood = true }
                    .padding(.trailing, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Size.tabBar + Theme.Spacing.md)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            keyboardUp = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            keyboardUp = false
        }
        .fullScreenCover(isPresented: $addingHabit) {
            NewHabitView()
        }
        .sheet(isPresented: $loggingMood) {
            MoodPickerSheet()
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
