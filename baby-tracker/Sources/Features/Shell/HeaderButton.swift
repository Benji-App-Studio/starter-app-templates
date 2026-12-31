import SwiftUI

/// The round button in the header, with an optional count.
struct HeaderButton: View {
    let symbol: String
    var badge = 0

    var body: some View {
        Image(systemName: symbol)
            .font(.callout.weight(.medium))
            .foregroundStyle(Theme.ink)
            .contentTransition(.symbolEffect(.replace))
            .frame(width: Theme.Size.headerButton, height: Theme.Size.headerButton)
            .background(Theme.surface, in: .circle)
            .overlay(alignment: .topTrailing) {
                if badge > 0 {
                    Text("\(badge)")
                        .font(Theme.Typeface.micro.weight(.bold).monospacedDigit())
                        .foregroundStyle(Theme.onApricot)
                        .frame(minWidth: 18, minHeight: 18)
                        .background(Theme.apricot, in: .circle)
                        .offset(x: 5, y: -5)
                }
            }
            .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
            .contentShape(.circle)
    }
}
