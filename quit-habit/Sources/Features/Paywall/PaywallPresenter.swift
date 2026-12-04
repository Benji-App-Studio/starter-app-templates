import SwiftUI

extension View {
    /// Shows the paywall sheet while `isPresented` is true.
    func paywallSheet(isPresented: Binding<Bool>) -> some View {
        sheet(isPresented: isPresented) {
            PaywallSheet()
        }
    }
}
