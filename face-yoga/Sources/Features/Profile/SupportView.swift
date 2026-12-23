import SwiftUI

/// Support and Help: common questions that open in place, and a way to write to support.
struct SupportView: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(SupportConfig.topics) { topic in
                    DisclosureGroup {
                        Text(topic.answer)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, Theme.Spacing.xs)
                    } label: {
                        Text(topic.question)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.leading)
                            .frame(minHeight: Theme.Size.tapTarget)
                    }
                    .tint(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Contact support") { if let url = AppConfig.contactURL { openURL(url) } }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .navigationTitle("Support and Help")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }
}
