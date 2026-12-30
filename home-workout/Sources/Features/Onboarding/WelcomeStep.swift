import SwiftUI

/// Step 1: four short pages you can swipe through; the button skips ahead from any of them. The
/// partners move on the page you are on. One page explains Rally's streak hearts.
struct WelcomeStep: View {
    @Binding var page: Int
    @Environment(\.dynamicTypeSize) private var typeSize

    struct Page {
        enum Art {
            /// A partner doing a move, in a white disc.
            case move(Partner, Exercise)
            /// A partner who waves at you.
            case wave(Partner)
            /// A badge from the asset catalog, such as `badge-hearts`.
            case badge(String)
        }

        let art: Art
        let title: String
        let body: String
    }

    static let pages: [Page] = [
        Page(art: .move(.juno, .jumpingJacks), title: "Seven minutes, no gear",
             body: "Short circuits of bodyweight moves you can do in a living room."),
        Page(art: .move(.remy, .squat), title: "A plan built around you",
             body: "Your goal, level and any aches shape every workout."),
        Page(art: .badge("badge-hearts"), title: "Hearts keep your streak",
             body: "Three hearts a month cover the days life gets in the way."),
        Page(art: .wave(.juno), title: "A partner in your ear",
             body: "Juno or Remy shows each move and counts you down out loud."),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text("Welcome to \(AppConfig.name)")
                .font(Theme.Typeface.question)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.top, Theme.Spacing.lg)
                .padding(.horizontal, Theme.Spacing.gutter)
                .accessibilityAddTraits(.isHeader)
            TabView(selection: $page) {
                ForEach(Self.pages.indices, id: \.self) { index in
                    pageView(Self.pages[index], isShown: index == page).tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            dots
        }
        .sensoryFeedback(.selection, trigger: page)
    }

    private func pageView(_ page: Page, isShown: Bool) -> some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    Spacer(minLength: 0)
                    art(page.art, isShown: isShown)
                        // The two lines of words below come first; on a small phone the art gives way.
                        .frame(maxHeight: typeSize.isAccessibilitySize ? 150 : min(340, max(150, proxy.size.height - 120)))
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(page.title)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                        Text(page.body)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    /// Only the page on screen moves.
    @ViewBuilder private func art(_ art: Page.Art, isShown: Bool) -> some View {
        switch art {
        case .move(let partner, let move):
            MotionDisc(partner: partner, pose: move.rawValue, isPlaying: isShown)
        case .wave(let partner):
            PartnerMotion(partner: partner, pose: "ready", isPlaying: isShown)
        case .badge(let name):
            Image(decorative: name)
                .resizable()
                .scaledToFit()
                .padding(Theme.Spacing.section)
        }
    }

    private var dots: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(Self.pages.indices, id: \.self) { index in
                Circle()
                    .fill(index == page ? Theme.accent : Theme.muted.opacity(0.35))
                    .frame(width: 7, height: 7)
            }
        }
        .animation(Motion.quick, value: page)
        .accessibilityElement()
        .accessibilityLabel("Page \(page + 1) of \(Self.pages.count)")
    }
}
