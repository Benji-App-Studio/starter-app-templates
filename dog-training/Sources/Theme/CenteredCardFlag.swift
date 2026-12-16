import SwiftUI

/// The Bool form of a centred card: mirrors `isPresented` into an optional for the presenter.
struct CenteredCardFlag<Card: View>: ViewModifier {
    @Binding var isPresented: Bool
    @ViewBuilder let card: () -> Card

    @State private var token: Int?

    func body(content: Content) -> some View {
        content
            .onChange(of: isPresented, initial: true) { _, new in token = new ? 1 : nil }
            .onChange(of: token) { _, new in if new == nil, isPresented { isPresented = false } }
            .centeredCard(item: $token) { _ in card() }
    }
}
