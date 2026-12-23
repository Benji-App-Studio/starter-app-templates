import SwiftUI

/// Shows a card centred over the dimmed screen, in place of a system alert or a small sheet, while
/// `item` is non-nil; the card is built from that item. The cover itself appears without
/// animation; the scrim fades and the card fades and settles in.
struct CenteredCardPresenter<Item: Equatable, Card: View>: ViewModifier {
    @Binding var item: Item?
    @ViewBuilder let card: (Item) -> Card

    /// The item on screen, kept while the card fades out after `item` is cleared.
    @State private var current: Item?
    @State private var covers = false

    func body(content: Content) -> some View {
        // Read here, in the body, so a change re-renders the cover; state read inside the cover's
        // closures is not tracked and the card would stay empty.
        let isOpen = item != nil
        let shown = current.map(card)
        return content
            .onChange(of: item, initial: true) { _, new in
                guard let new else { return }
                current = new
                guard !covers else { return }
                // Presents on the next turn, once `current` is in place for the cover's first frame.
                Task { @MainActor in
                    var transaction = Transaction()
                    transaction.disablesAnimations = true
                    withTransaction(transaction) { covers = true }
                }
            }
            .fullScreenCover(isPresented: $covers) {
                CenteredCardStage(isOpen: isOpen) {
                    var transaction = Transaction()
                    transaction.disablesAnimations = true
                    withTransaction(transaction) {
                        covers = false
                        current = nil
                    }
                } card: {
                    if let shown { shown }
                }
                .presentationBackground(.clear)
            }
    }
}

extension View {
    /// Presents a card built from `item`, centred over a dimmed screen, while `item` is non-nil.
    /// The card closes itself by setting `item` to nil.
    func centeredCard<Item: Equatable, Card: View>(item: Binding<Item?>,
                                                   @ViewBuilder card: @escaping (Item) -> Card) -> some View {
        modifier(CenteredCardPresenter(item: item, card: card))
    }

    /// Presents `card` centred over a dimmed screen while `isPresented` is true. The card closes
    /// itself by setting `isPresented` to false.
    func centeredCard<Card: View>(isPresented: Binding<Bool>, @ViewBuilder card: @escaping () -> Card) -> some View {
        modifier(CenteredCardFlag(isPresented: isPresented, card: card))
    }
}
