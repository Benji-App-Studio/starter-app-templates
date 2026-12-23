import SwiftUI

/// A cream pill with the balance and a + that opens the shop or the paywall, the treat icon
/// tucked over its left end.
struct CurrencyPill: View {
    let currency: Currency
    let amount: Int
    let onPlus: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text(amount, format: .number)
                .font(Theme.Typeface.pill)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: Double(amount)))
                .lineLimit(1)
                .minimumScaleFactor(Theme.Typeface.fit)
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
        .frame(minWidth: Theme.Size.pillWidth, alignment: .trailing)
        .padding(.leading, Theme.Size.pillIcon * 0.75)
        .frame(height: Theme.Size.pill)
        .background(Capsule().fill(Theme.cream))
        .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
        // The treat sits on the pill's left end, bigger than the pill, like a sticker.
        .overlay(alignment: .leading) {
            Image(decorative: currency.icon)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.pillIcon * 1.35, height: Theme.Size.pillIcon * 1.35)
                .rotationEffect(.degrees(-10))
                .offset(x: -Theme.Size.pillIcon * 0.45)
                .accessibilityHidden(true)
        }
        .padding(.leading, Theme.Size.pillIcon * 0.45)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(amount) \(currency.name.lowercased())")
        .animation(Motion.quick, value: amount)
    }
}
