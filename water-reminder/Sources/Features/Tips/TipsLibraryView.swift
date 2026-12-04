import SwiftUI

/// Every tip by category, in two columns, with a check on the ones already read.
struct TipsLibraryView: View {
    let today: String
    let isPro: Bool
    let onPaywall: () -> Void

    @Environment(Rewards.self) private var rewards
    @Environment(\.dismiss) private var dismiss
    @State private var story: Tip?

    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                HStack {
                    Text("Hydration tips").font(Theme.Typeface.title).foregroundStyle(Theme.ink)
                    Spacer()
                    CloseButton { dismiss() }
                }
                ForEach(TipCategory.allCases) { category in
                    let tips = TipCatalog.all.filter { $0.category == category }
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionTitle(title: category.title, done: tips.filter(rewards.isRead).count, total: tips.count,
                                     color: Color(light: category.color, dark: category.color))
                        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                            ForEach(tips) { tip in
                                Button { open(tip) } label: {
                                    TipCard(tip: tip, isRead: rewards.isRead(tip), locked: !available(tip) && !rewards.isRead(tip))
                                        .frame(height: Theme.Size.tipThumb)
                                }
                                .buttonStyle(PressStyle())
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .sheet(item: $story) { tip in TipStoryView(tip: tip) }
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
