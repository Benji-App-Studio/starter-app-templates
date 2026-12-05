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
                    Picker("Section", selection: $tab) {
                        ForEach(WellbeingTab.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Group {
                        switch tab {
                        case .hygiene: ArticleList(kind: .hygiene)
                        case .relaxation: ArticleList(kind: .relaxation)
                        case .sounds: SoundList()
                        }
                    }
                    .transition(.opacity)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.quick, value: tab)
            }
            .scrollIndicators(.hidden)
            .statusBarScrim()
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .appDestinations()
        }
        .sensoryFeedback(.selection, trigger: tab)
        .fullScreenCover(isPresented: $showsCalendar) { CalendarView() }
    }
}
