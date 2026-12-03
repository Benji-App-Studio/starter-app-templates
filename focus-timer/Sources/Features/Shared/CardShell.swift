import SwiftUI

/// The cream card every overlay uses: thick plum outline on a solid plum edge, an optional title
/// and close button. Content scrolls when it is taller than the screen allows.
struct CardShell<Content: View>: View {
    var title: String?
    var onClose: (() -> Void)?
    @ViewBuilder var content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
        ViewThatFits(in: .vertical) {
            inner
            ScrollView { inner }
                .scrollBounceBehavior(.basedOnSize)
        }
        .frame(maxWidth: Theme.Size.cardMaxWidth)
        .background(shape.fill(Theme.cream))
        .overlay(shape.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
        .background(shape.fill(Theme.ink).offset(y: Theme.Edge.card))
        .overlay(alignment: .topTrailing) {
            if let onClose {
                CloseButton(action: onClose)
                    .offset(x: Theme.Spacing.xs, y: -Theme.Spacing.sm)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }

    private var inner: some View {
        VStack(spacing: Theme.Spacing.md) {
            if let title {
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, onClose == nil ? 0 : Theme.Spacing.xl)
            }
            content
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity)
    }
}
