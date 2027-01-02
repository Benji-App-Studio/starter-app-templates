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
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollHead(title) { dismiss() }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if Foot.self != EmptyView.self {
                foot
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .frame(maxWidth: .infinity)
                    .background(Theme.page)
                    .background(alignment: .top) {
                        // The page runs out softly above the button.
                        LinearGradient(colors: [Theme.page.opacity(0), Theme.page], startPoint: .top, endPoint: .bottom)
                            .frame(height: 22)
                            .offset(y: -22)
                            .allowsHitTesting(false)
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

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.ink)
                .frame(width: 40, height: 40)
                .background(Theme.card, in: .circle)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(.circle)
        }
        .buttonStyle(SinkStyle())
        .accessibilityLabel("Close")
    }
}
