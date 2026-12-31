import SwiftUI

/// Shows the paywall while `Router` holds a request, goes on with the wish once Premium is active and
/// says so. Only the topmost page can present, so a sheet with Pro features carries its own.
private struct ProSheet: ViewModifier {
    @Environment(Router.self) private var router
    @Environment(AppModel.self) private var model
    let request: ReferenceWritableKeyPath<Router, ProRequest?>
    /// Height of a bar at the bottom of the page, which the message stays above.
    let room: CGFloat
    @State private var toast: ToastMessage?

    func body(content: Content) -> some View {
        @Bindable var router = router
        content
            .toast($toast, room: room)
            .sheet(item: $router[dynamicMember: request]) { wish in
                PaywallView(reason: wish.reason) { router[keyPath: request] = nil }
            }
            .onChange(of: model.entitled) { _, entitled in
                guard entitled, let wish = router[keyPath: request] else { return }
                router[keyPath: request] = nil
                Task {
                    // The next sheet can only come once the paywall is gone.
                    try? await Task.sleep(for: Motion.beforeKeyboard)
                    toast = ToastMessage(text: "Premium is on")
                    wish.continuation()
                }
            }
    }
}

extension View {
    func proSheet(_ request: ReferenceWritableKeyPath<Router, ProRequest?>, room: CGFloat = 0) -> some View {
        modifier(ProSheet(request: request, room: room))
    }
}
