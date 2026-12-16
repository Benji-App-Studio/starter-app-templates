import SwiftUI

/// Shows a card centred over the dimmed screen, in place of a system alert or a small sheet. The
/// cover itself appears without animation; the scrim fades and the card fades and settles in.
struct CenteredCardPresenter<Card: View>: ViewModifier {
    @Binding var isPresented: Bool
    @ViewBuilder let card: () -> Card

    @State private var covers = false

    func body(content: Content) -> some View {
        content
            .onChange(of: isPresented, initial: true) { _, new in
                guard new, !covers else { return }
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) { covers = true }
            }
            .fullScreenCover(isPresented: $covers) {
                CenteredCardStage(isPresented: $isPresented, covers: $covers, card: card)
                    .presentationBackground(.clear)
            }
    }
}

extension View {
    /// Presents `card` centred over a dimmed screen while `isPresented` is true. The card closes
    /// itself by setting `isPresented` to false.
    func centeredCard<Card: View>(isPresented: Binding<Bool>, @ViewBuilder card: @escaping () -> Card) -> some View {
        modifier(CenteredCardPresenter(isPresented: isPresented, card: card))
    }
}
