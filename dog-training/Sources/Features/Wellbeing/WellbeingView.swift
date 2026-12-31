import SwiftUI

/// Wellbeing: Hygiene, Relaxation and Sounds beside each other, with the care Calendar at the top right.
struct WellbeingView: View {
    @State private var tab: WellbeingTab = .hygiene
    @State private var shown: WellbeingTab = .hygiene
    @State private var forward = true
    @State private var showsCalendar = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    TabHeader {
                        PillButton(title: "Calendar", symbol: "calendar") { showsCalendar = true }
                    }
                    PillSegments(options: WellbeingTab.allCases, selection: $tab) { $0.title }
                    ZStack(alignment: .top) {
                        page(shown)
                            .id(shown)
                            .transition(TimeSlide(forward: forward))
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            .tabPage()
            .statusBarScrim()
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .appDestinations()
        }
        .onChange(of: tab) { old, new in
            // The side it comes from is set before the page changes.
            forward = WellbeingTab.allCases.firstIndex(of: new)! > WellbeingTab.allCases.firstIndex(of: old)!
            withAnimation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion)) { shown = new }
        }
        .fullScreenCover(isPresented: $showsCalendar) { CalendarView() }
    }

    @ViewBuilder
    private func page(_ tab: WellbeingTab) -> some View {
        switch tab {
        case .hygiene: ArticleList(kind: .hygiene)
        case .relaxation: ArticleList(kind: .relaxation)
        case .sounds: SoundList()
        }
    }
}
