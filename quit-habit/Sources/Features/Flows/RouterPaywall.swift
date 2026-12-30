import SwiftData
import SwiftUI

/// The paywall over a locked item; closing it goes back to that item. A purchase wins "The winning trial".
struct RouterPaywall: View {
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(Celebrations.self) private var celebrations

    var body: some View {
        PaywallView(onPurchased: purchased, onClose: router.close)
    }

    private func purchased() {
        TrophyAwarder.award(.winningTrial, in: context, celebrations: celebrations)
        router.close()
    }
}
