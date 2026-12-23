import SwiftUI

/// "Based on your answers, here's what you can achieve in one year" — four white cards on the sky.
struct YearValueStep: View {
    let profile: UserProfile
    let onContinue: () -> Void

    var body: some View {
        let math = QuitMath(profile: profile, slippedUnits: 0, substituteSpend: 0, now: .now)
        let units = math.unitsPerDay * 365
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Based on your answers, here's what you can achieve in **one year** with \(AppConfig.name).")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .padding(.bottom, Theme.Spacing.xs)
                    .accessibilityAddTraits(.isHeader)
                YearValueCard(art: .valueCoins, tint: Theme.sun, value: Currency.format(math.moneyPerDay * 365, code: profile.currencyCode), caption: "saved")
                YearValueCard(art: .valueNosmoke, tint: Theme.coral, value: Int(units).formatted(), caption: "cigarettes not smoked")
                YearValueCard(art: .valuePacks, tint: Theme.lilac, value: Int((units / Double(max(profile.perPack, 1))).rounded()).formatted(), caption: "packs you won't buy")
                YearValueCard(art: .valueHourglass, tint: Theme.accent, value: "\(Int(math.minutesPerDay * 365 / 60).formatted()) hours", caption: "of your time given back")
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background { SkyBackground(showsHills: true) }
        .footerButton("Continue", tint: Theme.surface, foreground: Theme.ink, fade: .clear, action: onContinue)
    }
}
