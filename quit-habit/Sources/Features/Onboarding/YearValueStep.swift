import SwiftUI

/// "Based on your information, here's what you can achieve in one year".
struct YearValueStep: View {
    let profile: UserProfile
    let onContinue: () -> Void

    var body: some View {
        let math = QuitMath(profile: profile, slippedUnits: 0, substituteSpend: 0, now: .now)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Based on your answers, here's what you can achieve in one year")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                YearValueCard(symbol: "banknote", tint: Theme.mint, value: Currency.format(math.moneyPerDay * 365, code: profile.currencyCode), caption: "saved")
                YearValueCard(symbol: "nosign", tint: Theme.coral, value: Int(math.unitsPerDay * 365).formatted(), caption: "cigarettes not smoked")
                YearValueCard(symbol: "hourglass", tint: Theme.accent, value: Int(math.minutesPerDay * 365 / 60).formatted(), caption: "hours given back")
                Art.pipCheer.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.tile * 1.6, height: Theme.Size.tile * 1.6)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footerButton("Continue", action: onContinue)
    }
}
