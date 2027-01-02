import SwiftUI

extension View {
    /// For a page that scrolls and can be closed: the cross stays in place, and as soon as the title has left, it stands small
    /// beside the cross. Without that the page would scroll through under the cross.
    func scrollHead(_ title: String, top: CGFloat = Theme.Spacing.lg, onClose: @escaping () -> Void) -> some View {
        modifier(ScrollHead(title: title, top: top, onClose: onClose))
    }
}

private struct ScrollHead: ViewModifier {
    let title: String
    let top: CGFloat
    let onClose: () -> Void
    /// 0 at the top, 1 as soon as the title has left.
    @State private var away = 0.0

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: Double.self) { min(1, max(0, ($0.contentOffset.y + $0.contentInsets.top - 12) / 36)) } action: { _, new in away = new }
            .overlay(alignment: .top) { smallTitle }
            .overlay(alignment: .topTrailing) {
                CloseButton(action: onClose)
                    .shadow(color: .black.opacity(0.1), radius: 8, y: 2)
                    .padding(.top, top)
                    .padding(.trailing, Theme.Spacing.gutter)
            }
    }

    private var smallTitle: some View {
        Text(title)
            .font(Theme.Typeface.heading)
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .offset(y: 10 * (1 - away))
            .frame(maxWidth: .infinity, minHeight: Theme.Size.hit, alignment: .leading)
            .padding(.leading, Theme.Spacing.gutter)
            .padding(.trailing, Theme.Spacing.gutter + Theme.Size.hit)
            .padding(.top, top)
            .background(alignment: .top) {
                Theme.page
                    .overlay(alignment: .bottom) {
                        LinearGradient(colors: [Theme.page, Theme.page.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 18).offset(y: 18)
                    }
            }
            .opacity(away)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
