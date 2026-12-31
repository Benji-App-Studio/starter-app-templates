import SwiftUI

/// Which activities History shows. Changes apply at once, so the days behind the sheet follow.
struct HistoryFilterSheet: View {
    let isParent: Bool
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Show in History", symbol: "xmark", label: "Close", action: { dismiss() }) {
                if !navigator.hiddenCards.isEmpty {
                    Button("Show all") { navigator.hiddenCards = [] }
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.minTap)
                }
            }
            ScrollView {
                FormGroup {
                    ForEach(model.visibleCards(parent: isParent)) { card in
                        let isOn = !navigator.hiddenCards.contains(card)
                        Button {
                            if isOn { navigator.hiddenCards.insert(card) } else { navigator.hiddenCards.remove(card) }
                        } label: {
                            HStack(spacing: Theme.Spacing.sm) {
                                KindBadge(icon: card.icon, tint: card.tint)
                                Text(card.title)
                                    .font(Theme.Typeface.rowLabel)
                                    .foregroundStyle(Theme.ink)
                                Spacer()
                                PickMark(isOn: isOn)
                            }
                            .padding(.horizontal, Theme.Spacing.md)
                            .padding(.vertical, Theme.Spacing.xs)
                            .frame(minHeight: Theme.Size.row)
                            .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
        }
        .background(Theme.background)
        .sensoryFeedback(.selection, trigger: navigator.hiddenCards)
        .presentationDetents([.medium, .large])
    }
}
