import SwiftUI

/// Two short fact cards, each under a coloured band.
struct FactsStep: View {
    let title: String
    let onNext: () -> Void

    var body: some View {
        StepScaffold(title: title) {
            VStack(spacing: Theme.Spacing.md) {
                ForEach(ShowcaseConfig.facts) { fact in
                    VStack(spacing: 0) {
                        fact.tint.ink.frame(height: Theme.Spacing.xs)
                        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                            IconWell(symbol: fact.symbol, tint: fact.tint, size: Theme.Size.thumb)
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(fact.title)
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                                Text(fact.text)
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.muted)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(Theme.Spacing.md)
                    }
                    .background(Theme.surface)
                    .clipShape(.rect(cornerRadius: Theme.Radius.row))
                    .accessibilityElement(children: .combine)
                }
            }
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
    }
}
