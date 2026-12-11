import SwiftUI

/// Step 1: four short pages. The reference's community page is replaced by Rally's streak hearts.
struct WelcomeStep: View {
    @Binding var page: Int
    @Environment(\.dynamicTypeSize) private var typeSize

    struct Page {
        let partner: Partner
        let pose: String
        let title: String
        let body: String
    }

    static let pages: [Page] = [
        Page(partner: .juno, pose: "jumping-jacks", title: "Seven minutes, no gear",
             body: "Short circuits of bodyweight moves you can do in a living room. Fast work, short rests."),
        Page(partner: .remy, pose: "squat", title: "A plan built around you",
             body: "Your goal, level and any aches shape every workout. Moves that strain you get swapped."),
        Page(partner: .juno, pose: "cheer", title: "Keep your streak with hearts",
             body: "Three hearts a month cover the days life gets in the way. Your streak survives a missed day."),
        Page(partner: .remy, pose: "ready", title: "A partner who talks you through it",
             body: "Juno or Remy shows each move and counts you down out loud, so you can keep your eyes off the screen."),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            TabView(selection: $page) {
                ForEach(Self.pages.indices, id: \.self) { index in
                    pageView(Self.pages[index]).tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            dots
        }
        .sensoryFeedback(.selection, trigger: page)
    }

    private func pageView(_ page: Page) -> some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                PartnerArt(partner: page.partner, pose: page.pose)
                    .frame(maxHeight: typeSize.isAccessibilitySize ? 160 : 300)
                    .overlay(alignment: .bottom) {
                        if page.pose == "cheer" {
                            HeartsView(hearts: 3, size: 28)
                                .padding(.horizontal, Theme.Spacing.md)
                                .padding(.vertical, Theme.Spacing.xs)
                                .background(Theme.surface, in: .capsule)
                        }
                    }
                VStack(spacing: Theme.Spacing.xs) {
                    Text(page.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(page.body)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var dots: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(Self.pages.indices, id: \.self) { index in
                Capsule()
                    .fill(index == page ? Theme.accent : Theme.muted.opacity(0.4))
                    .frame(width: index == page ? 22 : 8, height: 8)
            }
        }
        .animation(Motion.quick, value: page)
        .accessibilityElement()
        .accessibilityLabel("Page \(page + 1) of \(Self.pages.count)")
    }
}
