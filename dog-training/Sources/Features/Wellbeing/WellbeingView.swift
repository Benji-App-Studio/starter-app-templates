import SwiftUI

/// Wellbeing: Hygiene, Relaxation and Sounds, with the care Calendar at the top right.
struct WellbeingView: View {
    @State private var tab: WellbeingTab = .hygiene
    @State private var showsCalendar = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    TabHeader {
                        PillButton(title: "Calendar", symbol: "calendar") { showsCalendar = true }
                    }
                    PillSegments(options: WellbeingTab.allCases, selection: $tab) { $0.title }
                    Group {
                        switch tab {
                        case .hygiene: ArticleList(kind: .hygiene)
                        case .relaxation: ArticleList(kind: .relaxation)
                        case .sounds: SoundList()
                        }
                    }
                    .transition(.opacity)
                    .animation(Motion.quick, value: tab)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            .miniPlayerClearance()
            .statusBarScrim()
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .appDestinations()
        }
        .fullScreenCover(isPresented: $showsCalendar) { CalendarView() }
    }
}
