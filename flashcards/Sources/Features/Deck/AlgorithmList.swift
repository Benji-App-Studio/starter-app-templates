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
                        router.showsPaywall = true
                    } else {
                        deck.algorithm = algorithm
                        onPick()
                    }
                } label: {
                    HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                        Image(systemName: algorithm.symbol)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(width: 36, height: 36)
                            .background(Theme.accentSoft, in: .rect(cornerRadius: 10))
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: Theme.Spacing.xs) {
                                Text(algorithm.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                                if locked { ProBadge() }
                            }
                            Text(algorithm.summary)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                            .contentTransition(.symbolEffect(.replace))
                    }
                    .padding(Theme.Spacing.md)
                    .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.control)
                            .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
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
