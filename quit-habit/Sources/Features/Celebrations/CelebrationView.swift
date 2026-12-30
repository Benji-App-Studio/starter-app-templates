import SwiftUI

/// Everything won by one action on one page: the clouds part, the trophy comes up over the hills like
/// the sun, and the points count up. Several trophies stand side by side; goals are listed.
struct CelebrationView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let moment: Moment
    /// False in onboarding, which has its own sky behind every page.
    var drawsSky = true
    let onClose: () -> Void
    @State private var isOpen = false
    /// The words come once the trophy is past their place.
    @State private var isTold = false
    @State private var points = 0

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                hero
                Group {
                    words
                    if !moment.goals.isEmpty {
                        MomentGoals(goals: moment.topGoals)
                            .gust(3)
                    }
                    if moment.points > 0 {
                        pointsPill
                            .gust(4)
                    }
                }
                .environment(\.heldPhase, isTold ? 0 : -1)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.section)
            .frame(maxWidth: .infinity)
            // The words stand on a drawn sky, above the hills.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        // In the middle while it fits; from the top when larger text makes it scroll.
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .footerButton("Continue", tint: Theme.surface, foreground: Theme.ink, action: onClose)
        .overlay(alignment: .topTrailing) {
            if let win = moment.trophies.first {
                SharePictureButton(card: ShareCard(art: win.trophy.art, title: win.trophy.title, text: "I won this trophy by \(win.trophy.reason)"))
                    .padding(.trailing, Theme.Spacing.gutter)
                    .gustStill()
            }
        }
        .background {
            if drawsSky {
                // With Reduce Motion the clouds are apart from the start; only the trophy fades in.
                SkyScene(haze: isOpen || reduceMotion ? 0.08 : 1, sun: 0.5, walk: isOpen ? 0.5 : 0)
                    .ignoresSafeArea()
            }
        }
        .sensoryFeedback(.success, trigger: isOpen)
        .task { await open() }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }

    @ViewBuilder private var hero: some View {
        if moment.trophies.isEmpty {
            Art.nimbusProud.image
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.hero)
                .modifier(Sunrise(isUp: isOpen))
                .accessibilityHidden(true)
        } else {
            HStack(spacing: Theme.Spacing.sm) {
                ForEach(moment.trophies.prefix(3)) { win in
                    TrophyBadge(art: win.trophy.art, size: moment.trophies.count == 1 ? Theme.Size.trophyLarge : Theme.Size.trophyMedium)
                        .accessibilityHidden(true)
                }
            }
            .modifier(Sunrise(isUp: isOpen))
        }
    }

    private var words: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
                .gust(1)
            if let message {
                Text(message)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .gust(2)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var title: String {
        switch moment.trophies.count {
        case 0: moment.goals.count == 1 ? "Goal reached!" : "\(moment.goals.count) goals reached!"
        case 1: moment.trophies[0].trophy.title
        default: "\(moment.trophies.count) new trophies!"
        }
    }

    private var message: String? {
        switch moment.trophies.count {
        case 0: nil
        case 1: "You won this trophy by \(moment.trophies[0].trophy.reason)"
        default: moment.trophies.map(\.trophy.title).formatted(.list(type: .and))
        }
    }

    private var pointsPill: some View {
        Label {
            Text("+\(points)")
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(points)))
        } icon: {
            Image(systemName: "bolt.fill")
        }
        .font(Theme.Typeface.heading)
        .foregroundStyle(Theme.onSun)
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.sun, in: .capsule)
        .accessibilityLabel("\(moment.points) points")
    }

    private func open() async {
        guard !isOpen else { return }
        try? await Task.sleep(for: Motion.beforeClearing)
        withAnimation(Motion.reduced(Motion.clearing, reduceMotion: reduceMotion)) { isOpen = true }
        try? await Task.sleep(for: Motion.beforeWords)
        withAnimation(Motion.reduced(Motion.turn, reduceMotion: reduceMotion)) { isTold = true }
        try? await Task.sleep(for: Motion.beforePoints)
        withAnimation(Motion.reduced(Motion.reveal, reduceMotion: reduceMotion)) { points = moment.points }
    }
}
