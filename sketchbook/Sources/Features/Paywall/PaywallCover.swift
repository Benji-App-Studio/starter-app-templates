import SwiftUI

extension View {
    /// Shows the paywall over this view while `isPresented` is true. It closes itself after a
    /// purchase once the success message is read, or after a restore that finds a subscription.
    func paywallCover(_ isPresented: Binding<Bool>) -> some View {
        fullScreenCover(isPresented: isPresented) {
            PaywallView { isPresented.wrappedValue = false }
                .dynamicTypeSize(...Theme.typeLimit)
        }
    }
}
