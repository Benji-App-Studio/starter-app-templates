import SwiftUI

extension View {
    /// Opens the price page for a locked thing and closes it by itself after a purchase.
    func paywall(_ lock: Binding<PremiumLock?>) -> some View {
        sheet(item: lock) { lock in PaywallSheet(lock: lock) }
    }
}

private struct PaywallSheet: View {
    let lock: PremiumLock
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        VStack(spacing: 0) {
            KitchenHeader(scene: KitchenScene(height: textSize.isAccessibilitySize ? 110 : 148, look: DonutLook(mix: model.sprinkles), mood: .point, berryAt: 0.84))
                .padding(.top, Theme.Spacing.xs)
                .background { TableCloth().ignoresSafeArea(edges: .top) }
            PaywallPage(lock: lock, closeTitle: "Close") { dismiss() }
        }
        .background { Theme.page.ignoresSafeArea() }
        .presentationDragIndicator(.visible)
        .onChange(of: model.entitled) { _, entitled in if entitled { dismiss() } }
    }
}
