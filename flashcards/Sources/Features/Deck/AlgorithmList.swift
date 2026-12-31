import SwiftUI

/// The four presets with a lock on the Pro ones. Used by the sheet and by deck settings.
struct AlgorithmList: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Bindable var deck: Deck
    var onPick: () -> Void = {}

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ForEach(Algorithm.allCases) { algorithm in
                let isSelected = deck.algorithm == algorithm
                let locked = algorithm.isPro && !model.entitled
                Button {
                    if locked {
                        router.askForPro(.algorithm, fromSheet: true) { deck.algorithm = algorithm }
                    } else {
                        deck.algorithm = algorithm
                        onPick()
                    }
                } label: {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
                            Image(systemName: algorithm.symbol)
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                                .frame(width: 40, height: 40)
                                .background(Theme.accentSoft, in: .rect(cornerRadius: 12))
                                .accessibilityHidden(true)
                            Text(algorithm.title)
                                .font(Theme.Typeface.title)
                                .foregroundStyle(Theme.ink)
                                .multilineTextAlignment(.leading)
                            if locked { ProBadge() }
                            Spacer(minLength: 0)
                            Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                                .font(.title3)
                                .foregroundStyle(isSelected ? Theme.accent : Theme.hairline)
                                .contentTransition(.symbolEffect(.replace))
                                .accessibilityHidden(true)
                        }
                        Text(algorithm.summary)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(Theme.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(isSelected ? Theme.field : Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.card)
                            .strokeBorder(isSelected ? Theme.accent.opacity(0.6) : Theme.hairline, lineWidth: isSelected ? 1.5 : 1)
                    }
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: deck.algorithmRaw)
        .haptic(.selection, trigger: deck.algorithmRaw)
    }
}
