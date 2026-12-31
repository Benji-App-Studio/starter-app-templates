import SwiftUI

/// History's buttons in the header: list or 24-hour grid, and which activities show.
struct HistoryButtons: View {
    let profile: Profile
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator

    private var hidden: Int { navigator.hiddenCards.intersection(model.visibleCards(parent: profile.isParent)).count }

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Button { navigator.showsWeekGrid.toggle() } label: {
                HeaderButton(symbol: navigator.showsWeekGrid ? "list.bullet" : "chart.bar.yaxis")
            }
            .accessibilityLabel(navigator.showsWeekGrid ? "Show the day as a list" : "Show the week as a 24-hour grid")
            Button { navigator.sheet = .filters } label: {
                HeaderButton(symbol: "line.3.horizontal.decrease", badge: hidden)
            }
            .accessibilityLabel(hidden == 0 ? "Filters" : "Filters, \(hidden) hidden")
        }
        .buttonStyle(PressStyle())
        .sensoryFeedback(.selection, trigger: navigator.showsWeekGrid)
    }
}
