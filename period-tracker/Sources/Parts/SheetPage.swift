import SwiftUI

/// The frame of every sheet: a title on the left, a cross on the right, the content, and one button at the foot.
struct SheetPage<Content: View, Foot: View>: View {
    let title: String
    var note: String?
    @ViewBuilder let content: Content
    @ViewBuilder let foot: Foot
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        if let note {
                            Text(note).font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                        }
                    }
                    .padding(.top, 6)
                    Spacer(minLength: 0)
                    Color.clear.frame(width: Theme.Size.hit, height: Theme.Size.hit)
                }
                content
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Foot.self == EmptyView.self ? Theme.Spacing.xl : Theme.Spacing.xs)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollHead(title) { dismiss() }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if Foot.self != EmptyView.self {
                VStack(spacing: 0) {
                    // The page runs out softly above the button. This strip belongs to the foot, so a field that is used stays over it.
                    LinearGradient(colors: [Theme.page.opacity(0), Theme.page], startPoint: .top, endPoint: .bottom).frame(height: 24).allowsHitTesting(false)
                    foot
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.bottom, Theme.Spacing.sm)
                        .frame(maxWidth: .infinity)
                        .background(Theme.page)
                }
            }
        }
        .background(Theme.page.ignoresSafeArea())
        .presentationBackground(Theme.page)
        .presentationCornerRadius(34)
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }
}

extension SheetPage where Foot == EmptyView {
    init(title: String, note: String? = nil, @ViewBuilder content: () -> Content) {
        self.init(title: title, note: note, content: content) { EmptyView() }
    }
}

struct CloseButton: View {
    let action: () -> Void
    var body: some View { RoundButton(symbol: "xmark", name: "Close", action: action) }
}
