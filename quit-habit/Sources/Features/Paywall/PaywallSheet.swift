import SwiftData
import SwiftUI

/// The paywall over a locked item. A purchase wins "The winning trial", shown once the sheet closes.
struct PaywallSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(Celebrations.self) private var celebrations

    var body: some View {
        PaywallView(onPurchased: purchased, onClose: close)
            .overlay(alignment: .topTrailing) {
                IconButton(title: "Close", systemImage: "xmark", action: close)
                    .padding(.trailing, Theme.Spacing.xs)
            }
    }

    private func purchased() {
        TrophyAwarder.award(.winningTrial, in: context, celebrations: celebrations)
        dismiss()
    }

    private func close() {
        dismiss()
    }
}
