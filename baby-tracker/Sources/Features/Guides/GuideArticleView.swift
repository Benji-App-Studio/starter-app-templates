import SwiftUI

/// An article: full-bleed hero art, tag, serif title, the sections at a comfortable reading width, the
/// not-medical-advice note, more articles, and a table of contents pinned to the bottom.
struct GuideArticleView: View {
    let guide: Guide
    @State private var showsContents = false
    @ScaledMetric(relativeTo: .body) private var leading: CGFloat = 6

    private var more: [Guide] {
        Array(GuidesConfig.all.filter { $0.id != guide.id }.sorted { ($0.category == guide.category ? 0 : 1) < ($1.category == guide.category ? 0 : 1) }.prefix(3))
    }

    var body: some View {
        GeometryReader { outer in
        let headroom = outer.safeAreaInsets.top + Theme.Spacing.sm
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Color.clear
                        .frame(height: 340)
                        .frame(maxWidth: .infinity)
                        .overlay {
                            Image(guide.art)
                                .resizable()
                                .scaledToFill()
                        }
                        .clipped()
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                        GuideTag(category: guide.category, minutes: guide.minutes)
                        Text(guide.title)
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(guide.summary)
                            .font(Theme.Typeface.body.italic())
                            .foregroundStyle(Theme.secondary)
                            .lineSpacing(leading)
                        ForEach(guide.sections) { section in
                            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                                Text(section.heading)
                                    .font(Theme.Typeface.cardTitle)
                                    .foregroundStyle(Theme.ink)
                                    .accessibilityAddTraits(.isHeader)
                                Text(section.body)
                                    .font(Theme.Typeface.body)
                                    .foregroundStyle(Theme.ink)
                                    .lineSpacing(leading)
                            }
                            .padding(.top, Theme.Spacing.xs)
                            // The page runs under the status bar, so the jump target starts a bar's
                            // height above the heading and the heading lands below the back button.
                            .padding(.top, headroom)
                            .id(section.id)
                            .padding(.top, -headroom)
                        }
                        Text(GuidesConfig.disclaimer)
                            .font(Theme.Typeface.body.italic())
                            .foregroundStyle(Theme.secondary)
                            .lineSpacing(leading)
                            .padding(.top, Theme.Spacing.xs)

                        Text("More articles")
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                            .padding(.top, Theme.Spacing.xl)
                        ForEach(more) { other in
                            NavigationLink(value: other) { GuideMoreRow(guide: other) }
                                .buttonStyle(PressStyle())
                        }
                    }
                    .frame(maxWidth: 640, alignment: .leading)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.lg)
                    .padding(.bottom, Theme.Spacing.section)
                }
            }
            .ignoresSafeArea(edges: .top)
            .background(Theme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                GuideContents(sections: guide.sections, tint: guide.category.tint, isOpen: $showsContents) { section in
                    withAnimation(Motion.card) { showsContents = false }
                    withAnimation(Motion.step) { proxy.scrollTo(section.id, anchor: .top) }
                }
            }
            .toolbarVisibility(.visible, for: .navigationBar)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
        }
        }
    }
}
