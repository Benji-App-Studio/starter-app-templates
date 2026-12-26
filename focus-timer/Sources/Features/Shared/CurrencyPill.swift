import SwiftUI

/// A cream pill with the treat icon, the balance and a + that opens the shop or the paywall.
/// The icon sits inside the pill, at its left end.
struct CurrencyPill: View {
    let currency: Currency
    let amount: Int
    let onPlus: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(decorative: currency.icon)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.pillIcon, height: Theme.Size.pillIcon)
                .accessibilityHidden(true)
            Text(amount, format: .number)
                .font(Theme.Typeface.pill)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: Double(amount)))
                .lineLimit(1)
                .minimumScaleFactor(Theme.Typeface.fit)
                .frame(minWidth: Theme.Size.pillAmount)
            Button(action: onPlus) {
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .black))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(Theme.honey))
                    .overlay(Circle().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
                    .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(currency == .cookies ? "Get more cookies" : "Get pies with Pro")
        }
        .padding(.leading, Theme.Spacing.sm)
        .frame(height: Theme.Size.pill)
        .background(Capsule().fill(Theme.cream))
        .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(amount) \(currency.name.lowercased())")
        .animation(Motion.quick, value: amount)
    }
}
