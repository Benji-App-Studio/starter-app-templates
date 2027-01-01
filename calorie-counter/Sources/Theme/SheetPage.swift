import SwiftUI

/// The frame every sheet has: a title, a close button, a scrolling page and an optional button at the foot.
struct SheetPage<Content: View, Foot: View>: View {
    let title: String
    @ViewBuilder let content: Content
    @ViewBuilder let foot: Foot
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                content
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Text(title)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                RoundButton(title: "Close", symbol: "xmark") { dismiss() }
            }
            .padding(.leading, Theme.Spacing.gutter)
            .padding(.trailing, Theme.Spacing.sm)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xs)
            .background(Theme.page)
        }
        .footBar { foot }
        .background { Theme.page.ignoresSafeArea() }
        .presentationBackground(Theme.page)
        .presentationCornerRadius(Theme.Radius.sheet)
    }
}

extension SheetPage where Foot == EmptyView {
    init(title: String, @ViewBuilder content: () -> Content) {
        self.init(title: title, content: content) { EmptyView() }
    }
}
