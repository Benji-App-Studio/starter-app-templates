import SwiftUI

/// The soft paywall. After onboarding it fills the screen and its close button fades in after a
/// moment; opened from a locked feature it is a sheet that can be closed at once.
/// With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown.
struct PaywallView: View {
    /// True when presented as a sheet from inside the app.
    var isSheet = false
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var showsClose = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            if store.showsDashboardPaywall {
                DashboardPaywall()
            } else {
                TrialPaywall()
            }
            Button("Close", systemImage: "xmark", action: close)
                .labelStyle(.iconOnly)
                .font(.body.weight(.medium))
                .foregroundStyle(Theme.muted)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .padding(.leading, Theme.Spacing.xs)
                .opacity(showsClose ? 1 : 0)
                .disabled(!showsClose)
                .animation(Motion.screen, value: showsClose)
        }
        .task {
            if !isSheet { try? await Task.sleep(for: Motion.closeDelay) }
            showsClose = true
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled && isSheet { dismiss() }
        }
    }

    private func close() {
        if isSheet {
            dismiss()
        } else {
            model.paywallDismissed = true
        }
    }
}

extension View {
    /// The paywall as a sheet, for a locked topic, theme or tool.
    func paywallSheet(isPresented: Binding<Bool>) -> some View {
        sheet(isPresented: isPresented) {
            PaywallView(isSheet: true)
        }
    }
}
