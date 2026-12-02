import SwiftUI

/// The Budgets tab: the month as one ring of category limits, then one ruled line per category.
struct BudgetsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @State private var now = Date.now

    var body: some View {
        BudgetsLedger(period: model.period(at: now), now: now, currency: model.currency, startedAt: model.startedAt)
            .background(Theme.paper)
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { now = .now }
            }
    }
}
