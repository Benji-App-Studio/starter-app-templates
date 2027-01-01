import SwiftUI

/// Every letter, by subject. The three of today are open for everyone.
struct LettersView: View {
    let onOpen: (Tip) -> Void
    let onLocked: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(DayClock.self) private var clock
    @Environment(Rewards.self) private var rewards

    private var today: [Tip] { TipCatalog.today(clock.today) }

    var body: some View {
        SheetPage(title: "Letters", note: model.entitled ? nil : "Three new ones are open every day.") {
            section("Today", today)
            ForEach(TipCategory.allCases) { category in
                section(category.title, TipCatalog.all.filter { $0.category == category })
            }
        }
    }

    private func section(_ title: String, _ tips: [Tip]) -> some View {
        Card(padding: Theme.Spacing.md, spacing: 0) {
            CardTitle(title).padding(.bottom, Theme.Spacing.xs)
            ForEach(tips) { tip in
                if tip.id != tips.first?.id { RowLine(inset: 64) }
                row(tip)
            }
        }
    }

    private func row(_ tip: Tip) -> some View {
        let isLocked = !model.entitled && !today.contains { $0.id == tip.id }
        return Button { isLocked ? onLocked() : onOpen(tip) } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Image(tip.art)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 52, height: 52)
                    .clipShape(.rect(cornerRadius: 12))
                    .opacity(isLocked ? 0.5 : 1)
                    .accessibilityHidden(true)
                Text(tip.title)
                    .font(Theme.Typeface.strong)
                    .foregroundStyle(isLocked ? Theme.secondary : Theme.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: isLocked ? "lock.fill" : rewards.isRead(tip) ? "envelope.open" : "envelope.fill")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(isLocked || rewards.isRead(tip) ? Theme.secondary : Theme.accent)
            }
            .padding(.vertical, Theme.Spacing.xs)
            .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .accessibilityLabel(tip.title)
        .accessibilityValue(isLocked ? "With Pro" : rewards.isRead(tip) ? "Read" : "New")
    }
}
