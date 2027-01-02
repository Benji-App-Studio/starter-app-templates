import SwiftUI

/// A page that lies on the table: the candle and Pip are seen above it. Its button stays above the keyboard, and when the
/// room between them gets small the page comes up a little.
struct TablePanel<Content: View, Foot: View>: View {
    let layout: TableLayout
    /// The room this page needs. On a small phone it covers a part of the scene for it.
    var needs: CGFloat = 0
    @ViewBuilder let content: Content
    @ViewBuilder let foot: Foot
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var keyboard: CGFloat = 0

    private var height: CGFloat {
        let most = layout.size.height - layout.safeTop
        // Very large text needs the room more than the scene does.
        return textSize.isAccessibilitySize ? most - 40 : min(most, max(needs, layout.size.height - layout.panelEdge))
    }

    private var lift: CGFloat {
        guard keyboard > 0 else { return 0 }
        let room = height - keyboard
        return min(max(0, 310 - room), layout.size.height - height - layout.safeTop)
    }

    var body: some View {
        VStack(spacing: 0) {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .mask(alignment: .bottom) { SoftFoot() }
            foot
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, max(keyboard > 0 ? keyboard - lift + Theme.Spacing.sm : 0, layout.barLift + 4))
        }
        .background(Theme.page)
        .clipShape(.rect(topLeadingRadius: Theme.Radius.panel, topTrailingRadius: Theme.Radius.panel))
        .shadow(color: .black.opacity(0.16), radius: 24, y: -6)
        .frame(height: height)
        // The page goes on under the screen, so nothing shows between it and the keyboard while both move.
        .background(alignment: .bottom) { Theme.page.frame(height: 360).offset(y: 350) }
        .frame(maxHeight: .infinity, alignment: .bottom)
        // It moves as one piece; a page that changes its height lets the scrolled words jump.
        .offset(y: -lift)
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { note in
            guard let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            withAnimation(Motion.quick) { keyboard = max(0, layout.size.height - frame.minY) }
        }
    }
}

/// The content runs out softly above the button.
private struct SoftFoot: View {
    var body: some View {
        VStack(spacing: 0) {
            Color.black
            LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: 18)
        }
    }
}
