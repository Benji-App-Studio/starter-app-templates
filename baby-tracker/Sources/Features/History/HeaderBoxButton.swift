import SwiftUI

/// The small outlined square on the History header (filters, more), with an optional count badge.
struct HeaderBoxButton: View {
    let symbol: String
    var badge: Int = 0

    var body: some View {
        Image(systemName: symbol)
            .font(.body.weight(.medium))
            .foregroundStyle(Theme.ink)
            .frame(width: 52, height: 36)
            .overlay { RoundedRectangle(cornerRadius: Theme.Radius.field).strokeBorder(Theme.ink, lineWidth: 1.5) }
            .overlay(alignment: .topTrailing) {
                if badge > 0 {
                    Text("\(badge)")
                        .font(Theme.Typeface.micro.weight(.bold).monospacedDigit())
                        .foregroundStyle(Theme.onApricot)
                        .frame(minWidth: 18, minHeight: 18)
                        .background(Theme.apricot, in: .circle)
                        .offset(x: 6, y: -6)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(minWidth: Theme.Size.minTap, minHeight: Theme.Size.minTap)
            .contentShape(.rect)
            .animation(Motion.quick, value: badge)
    }
}
