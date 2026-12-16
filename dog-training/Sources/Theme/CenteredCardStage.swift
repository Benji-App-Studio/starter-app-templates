import SwiftUI

/// The inside of a centred card's cover: the scrim and the card, which grows to a scroll view when
/// large text makes it taller than the screen.
struct CenteredCardStage<Card: View>: View {
    @Binding var isPresented: Bool
    @Binding var covers: Bool
    let card: () -> Card

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        ZStack {
            Color.black
                .opacity(shown ? Theme.scrimOpacity : 0)
                .ignoresSafeArea()
                .accessibilityHidden(true)
            if shown {
                ViewThatFits(in: .vertical) {
                    framed
                    ScrollView { framed.padding(.vertical, Theme.Spacing.xl) }
                        .scrollIndicators(.hidden)
                }
                .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .onAppear {
            withAnimation(Motion.quick) { shown = true }
        }
        .onChange(of: isPresented) { _, new in
            guard !new else { return }
            withAnimation(Motion.quick) {
                shown = false
            } completion: {
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) { covers = false }
            }
        }
    }

    private var framed: some View {
        card()
            .padding(Theme.Spacing.xl)
            .frame(maxWidth: Theme.Size.centeredCard)
            .background(Theme.background, in: .rect(cornerRadius: Theme.Radius.card))
            .shadow(color: Theme.shadow, radius: 24, y: 8)
            .padding(.horizontal, Theme.Spacing.gutter)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
    }
}
