import SwiftUI

/// Presents a centred card over a dimmed screen. The dim reaches over the tab bar because the card
/// is drawn in a transparent full-screen cover that does not slide; the card fades and scales in.
/// The card gets a `close` closure that plays the exit before the cover goes.
struct DialogCoverModifier<Card: View>: ViewModifier {
    @Binding var isPresented: Bool
    var warns = false
    @ViewBuilder let card: (_ close: @escaping () -> Void) -> Card
    @State private var shows = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $isPresented) {
                ZStack {
                    Color.black.opacity(shows ? Theme.Opacity.scrim : 0)
                        .ignoresSafeArea()
                        .onTapGesture { close() }
                        .accessibilityHidden(true)
                    if shows {
                        card(close)
                            .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.92)))
                    }
                }
                .presentationBackground(.clear)
                .onAppear {
                    withAnimation(Motion.respecting(reduceMotion, Motion.quick)) { shows = true }
                }
                .sensoryFeedback(.warning, trigger: shows) { _, new in new && warns }
            }
            .transaction(value: isPresented) { transaction in
                transaction.disablesAnimations = true
            }
    }

    private func close() {
        withAnimation(Motion.respecting(reduceMotion, Motion.quick)) { shows = false } completion: {
            isPresented = false
        }
    }
}

extension View {
    /// Shows a centred "Are you sure?" card while `isPresented` is true. Every action closes it first.
    func centeredDialog(isPresented: Binding<Bool>, title: String, message: String,
                        actions: [DialogAction]) -> some View {
        modifier(DialogCoverModifier(isPresented: isPresented, warns: actions.contains { $0.role == .destructive }) { close in
            CenteredDialog(title: title, message: message, actions: actions, dismiss: close)
        })
    }

    /// The same card for one item (the row being deleted): it shows while `item` is set and clears it on closing.
    func centeredDialog<Item>(item: Binding<Item?>, title: String, message: @escaping (Item) -> String,
                              actions: @escaping (Item) -> [DialogAction]) -> some View {
        modifier(ItemDialogModifier(item: item, title: title, message: message, actions: actions))
    }

    /// Shows any centred card (the trial-reminder prompts) the same way.
    func dialogCover<Card: View>(isPresented: Binding<Bool>,
                                 @ViewBuilder card: @escaping (_ close: @escaping () -> Void) -> Card) -> some View {
        modifier(DialogCoverModifier(isPresented: isPresented, card: card))
    }
}
