import SwiftUI

/// Every tip by category, each a row of cards that scrolls sideways, with a check on the ones
/// already read.
struct TipsLibraryView: View {
    let today: String
    let isPro: Bool
    let onPaywall: () -> Void

    @Environment(Rewards.self) private var rewards
    @Environment(\.dismiss) private var dismiss
    @State private var story: Tip?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Cards grow at accessibility sizes so their titles keep room.
    private var cardScale: CGFloat { typeSize.isAccessibilitySize ? 1.5 : 1 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                HStack {
                    Text("All tips").font(Theme.Typeface.title).foregroundStyle(Theme.ink)
                    Spacer()
                    CloseButton { dismiss() }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                ForEach(TipCategory.allCases) { category in
                    strip(category)
                }
            }
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .sheet(item: $story) { tip in TipStoryView(tip: tip) }
    }

    /// One category: a big coloured heading with its count, then its tips in a row that runs off the
    /// right edge.
    private func strip(_ category: TipCategory) -> some View {
        let tips = TipCatalog.all.filter { $0.category == category }
        return VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            SectionTitle(title: category.title, done: tips.filter(rewards.isRead).count, total: tips.count,
                         color: Color(light: category.color, dark: category.color), font: Theme.Typeface.display)
                .padding(.horizontal, Theme.Spacing.gutter)
            ScrollView(.horizontal) {
                LazyHStack(spacing: Theme.Spacing.xs) {
                    ForEach(tips) { tip in
                        Button { open(tip) } label: {
                            TipCard(tip: tip, isRead: rewards.isRead(tip), locked: !available(tip) && !rewards.isRead(tip))
                                .frame(width: Theme.Size.tipStripWidth * cardScale, height: Theme.Size.tipThumb * cardScale)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
            }
            .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
            .scrollIndicators(.hidden)
        }
    }

    private func available(_ tip: Tip) -> Bool {
        isPro || TipCatalog.today(today).contains { $0.id == tip.id }
    }

    private func open(_ tip: Tip) {
        if available(tip) || rewards.isRead(tip) {
            story = tip
        } else {
            onPaywall()
        }
    }
}
