import SwiftUI

extension View {
    /// Shows the paywall over this view. It closes itself once a subscription is active and the
    /// trial timeline, if any, has been closed.
    func paywallCover(_ isPresented: Binding<Bool>) -> some View {
        modifier(PaywallCover(isPresented: isPresented))
    }

    /// Shows the canvas over this view for as long as `request` is set.
    func canvasCover(_ request: Binding<CanvasRequest?>, onClose: (() -> Void)? = nil) -> some View {
        fullScreenCover(item: request, onDismiss: onClose) { request in
            CanvasView(request: request)
        }
    }
}

private struct PaywallCover: ViewModifier {
    @Binding var isPresented: Bool
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $isPresented) {
                PaywallView { isPresented = false }
            }
            .onChange(of: model.entitled) { _, entitled in
                // A restore has no timeline to show, so the cover can go straight away.
                if entitled, model.pendingTrialDays == 0 { isPresented = false }
            }
    }
}
