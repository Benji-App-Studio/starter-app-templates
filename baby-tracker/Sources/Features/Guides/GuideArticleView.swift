import SwiftUI

/// An article: full-bleed hero art, tag, serif title, the sections at a comfortable reading width, the
/// not-medical-advice note, more articles, and a table of contents pinned to the bottom.
struct GuideArticleView: View {
    let guide: Guide
    @Environment(Navigator.self) private var navigator
    @State private var showsContents = false
    /// True once the hero art has scrolled away; the bar under the status bar turns solid then.
    @State private var pastHero = false
    @State private var position = ScrollPosition()
    /// Where each heading starts in the article, measured from the top of the page.
    @State private var headingTops: [GuideSection.ID: CGFloat] = [:]
    @ScaledMetric(relativeTo: .body) private var leading: CGFloat = 6

    private var more: [Guide] {
        Array(GuidesConfig.all.filter { $0.id != guide.id }.sorted { ($0.category == guide.category ? 0 : 1) < ($1.category == guide.category ? 0 : 1) }.prefix(3))
    }

    var body: some View {
        GeometryReader { outer in
            // The page runs under the status bar and the back button. A jump from the contents list
            // must put its heading below them, so it stops that far before the heading.
            let barHeight = outer.safeAreaInsets.top
            let jumpOffset = barHeight + Theme.Spacing.md
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Color.clear
                        .frame(height: Self.heroHeight)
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
                                    .onGeometryChange(for: CGFloat.self) { geometry in
                                        geometry.frame(in: .named(Self.page)).minY
                                    } action: { top in
                                        headingTops[section.id] = top
                                    }
                                Text(section.body)
                                    .font(Theme.Typeface.body)
                                    .foregroundStyle(Theme.ink)
                                    .lineSpacing(leading)
                            }
                            .padding(.top, Theme.Spacing.xs)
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
                            Button { navigator.path.append(.guide(other)) } label: { GuideMoreRow(guide: other) }
                                .buttonStyle(PressStyle())
                        }
                    }
                    .frame(maxWidth: 640, alignment: .leading)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.lg)
                    .padding(.bottom, Theme.Spacing.section)
                }
                .coordinateSpace(.named(Self.page))
            }
            .scrollPosition($position)
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y > Self.heroHeight - barHeight
            } action: { _, isPast in
                pastHero = isPast
            }
            .ignoresSafeArea(edges: .top)
            // Solid page colour behind the status bar and the back button once the text is under them.
            .overlay(alignment: .top) {
                Theme.background
                    .frame(height: barHeight)
                    .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
                    .ignoresSafeArea(edges: .top)
                    .opacity(pastHero ? 1 : 0)
                    .animation(Motion.quick, value: pastHero)
                    .allowsHitTesting(false)
            }
            .background(Theme.background)
            .contentMargins(.bottom, GuideContents.barHeight, for: .scrollContent)
            .overlay(alignment: .bottom) {
                GuideContents(sections: guide.sections, tint: guide.category.tint, isOpen: $showsContents) { section in
                    withAnimation(Motion.card) { showsContents = false }
                    guard let top = headingTops[section.id] else { return }
                    withAnimation(Motion.step) { position.scrollTo(y: max(top - jumpOffset, 0)) }
                }
            }
            .toolbarVisibility(.visible, for: .navigationBar)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private nonisolated static let page = "guide-article"
    private nonisolated static let heroHeight: CGFloat = 340
}
