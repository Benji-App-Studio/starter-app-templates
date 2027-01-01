import SwiftUI

extension View {
    /// A white card on the page, 16 pt inside.
    func card(padding: CGFloat = Theme.Spacing.md) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card, style: .continuous))
            // A card that moves takes its words along as one piece.
            .geometryGroup()
    }

    /// The bar with the main button: the page runs out softly under it.
    func footBar(@ViewBuilder _ bar: () -> some View) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xs, content: bar)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.xs)
                .frame(maxWidth: .infinity)
                // It never scrolls, so at the largest text sizes it must leave room for the page.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .background { PageFade().ignoresSafeArea() }
        }
    }
}

/// The page color with a soft upper edge, for what floats over the foot of a page.
struct PageFade: View {
    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [Theme.page.opacity(0), Theme.page], startPoint: .top, endPoint: .bottom).frame(height: 22)
            Theme.page
        }
        .allowsHitTesting(false)
    }
}

/// A line between two rows of one card.
struct RowLine: View {
    var body: some View {
        Theme.hairline.frame(height: 1).accessibilityHidden(true)
    }
}

/// A filled share of a track, for macros, fasting and nutrients.
struct ShareBar: View {
    let share: Double
    let color: Color
    var height: CGFloat = 8
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Capsule().fill(Theme.track)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule().fill(color)
                        .frame(width: proxy.size.width * min(max(share, 0), 1))
                }
            }
            .clipShape(.capsule)
            .frame(height: height)
            .animation(reduceMotion ? nil : Motion.growBack, value: share)
            .accessibilityHidden(true)
    }
}

/// A number that counts to its new value.
struct CountingNumber: View, @MainActor Animatable {
    var value: Double

    init(_ value: Int) { self.value = Double(value) }

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text(Int(value.rounded()), format: .number).contentTransition(.identity)
    }
}
