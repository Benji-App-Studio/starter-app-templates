import SwiftUI

/// The layout every question shares: a centred title and subtitle, the content, and a fixed
/// action area above the home indicator. `placement` decides where the content sits when it is
/// shorter than the screen: answers sit just above Continue, in thumb reach, with the free space
/// under the title. Longer content (or large text) scrolls from the top as usual.
struct StepScaffold<Content: View, Footer: View, Accessory: View>: View {
    enum Placement { case top, center, bottom }

    let title: String
    var subtitle: String?
    var centered = true
    var placement: Placement = .top
    /// Sits right under the title, outside the placed content (the unit switch on height and
    /// weight).
    @ViewBuilder var accessory: Accessory
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: centered ? .center : .leading, spacing: 0) {
                    header
                    if Accessory.self != EmptyView.self {
                        accessory.padding(.top, Theme.Spacing.lg)
                    }
                    if placement != .top { Spacer(minLength: Theme.Spacing.xl) }
                    content
                        .padding(.top, placement == .top ? Theme.Spacing.xl : 0)
                    if placement != .bottom { Spacer(minLength: 0) }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.lg)
                .frame(minHeight: proxy.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            .statusBarScrim()
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) { footer }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .background(Theme.background)
        }
    }

    private var header: some View {
        VStack(alignment: centered ? .center : .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .multilineTextAlignment(centered ? .center : .leading)
        .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
    }
}

extension StepScaffold where Accessory == EmptyView {
    init(title: String, subtitle: String? = nil, centered: Bool = true, placement: Placement = .top,
         @ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) {
        self.init(title: title, subtitle: subtitle, centered: centered, placement: placement,
                  accessory: { EmptyView() }, content: content, footer: footer)
    }
}
