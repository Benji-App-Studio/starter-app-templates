import SwiftUI

extension View {
    /// The price page as a sheet from this view. For locked things inside a sheet or a cover, where
    /// RootView's sheet cannot open. Closes itself once the purchase goes through.
    func localPaywall(_ feature: Binding<ProFeature?>) -> some View {
        modifier(LocalPaywall(feature: feature))
    }
}

private struct LocalPaywall: ViewModifier {
    @Binding var feature: ProFeature?
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        content
            .sheet(item: $feature) { wanted in
                PaywallView(feature: wanted) { feature = nil }
            }
            .onChange(of: model.entitled) { _, entitled in
                if entitled { feature = nil }
            }
    }
}
