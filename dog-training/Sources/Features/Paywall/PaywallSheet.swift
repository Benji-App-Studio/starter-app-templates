import SwiftUI

extension View {
    /// Shows the plans when locked content or Settings asks for them. The app and the profile that covers it
    /// both carry this; only the one on top may answer.
    func paywallSheet(isOnTop: Bool) -> some View {
        modifier(PaywallSheet(isOnTop: isOnTop))
    }
}

private struct PaywallSheet: ViewModifier {
    let isOnTop: Bool

    @Environment(AppModel.self) private var model
    @State private var entry: PaywallEntry?

    func body(content: Content) -> some View {
        content
            .sheet(item: $entry, onDismiss: { model.presentedPaywall = nil }) { _ in
                PlansView { entry = nil }
            }
            .onChange(of: model.presentedPaywall) { _, next in
                if isOnTop { entry = next }
            }
    }
}
