import SwiftData
import SwiftUI

/// The paywall over a locked item. A purchase wins "The winning trial", shown once it closes.
struct RouterPaywall: View {
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(Celebrations.self) private var celebrations

    var body: some View {
        PaywallView(onPurchased: purchased, onClose: router.close)
            .overlay(alignment: .topTrailing) {
                IconButton(title: "Close", systemImage: "xmark", action: router.close)
                    .padding(.trailing, Theme.Spacing.xs)
            }
    }

    private func purchased() {
        TrophyAwarder.award(.winningTrial, in: context, celebrations: celebrations)
        router.close()
    }
}
