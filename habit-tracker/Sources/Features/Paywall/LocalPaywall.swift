import SwiftUI

extension View {
    /// The paywall as a sheet from this view. For Pro gates inside a sheet or full-screen cover,
    /// where RootView's sheet cannot present. Closes itself once the purchase goes through.
    func localPaywall(isPresented: Binding<Bool>) -> some View {
        modifier(LocalPaywall(isPresented: isPresented))
    }
}

private struct LocalPaywall: ViewModifier {
    @Binding var isPresented: Bool
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $isPresented) {
                PaywallView { isPresented = false }
            }
            .onChange(of: model.entitled) { _, entitled in
                if entitled { isPresented = false }
            }
    }
}
