import SwiftUI

/// A centred card over a dimmed screen, as the reference app uses for "How do you feel?" and
/// "What have you been up to?". Tapping the dim closes it.
struct FloatingCardModifier<Card: View>: ViewModifier {
    @Binding var isPresented: Bool
    @ViewBuilder var card: () -> Card
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay {
                if isPresented {
                    ZStack {
                        Color.black.opacity(Theme.Opacity.scrim)
                            .ignoresSafeArea()
                            .onTapGesture { isPresented = false }
                            .accessibilityLabel("Close")
                            .accessibilityAddTraits(.isButton)
                            .transition(.opacity)
                        card()
                            .padding(.vertical, Theme.Spacing.lg)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.Size.floatingCardHeight)
                            .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.sheet))
                            .shadow(color: .black.opacity(0.18), radius: 24, y: 10)
                            .padding(.horizontal, Theme.Size.floatingCardInset)
                            .accessibilityAddTraits(.isModal)
                            .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.94)))
                    }
                }
            }
            .animation(Motion.respecting(reduceMotion, Motion.card), value: isPresented)
    }
}

extension View {
    /// Shows `card` centred over a dimmed copy of this view while `isPresented` is true.
    func floatingCard<Card: View>(isPresented: Binding<Bool>, @ViewBuilder card: @escaping () -> Card) -> some View {
        modifier(FloatingCardModifier(isPresented: isPresented, card: card))
    }
}
