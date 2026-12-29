import SwiftUI

/// A bar that fills with honey, with a cookie riding its tip. Dark glass on the night, ink on cream
/// by day.
struct CookieBar: View {
    /// How full the bar is, from 0 to 1.
    let share: Double
    var isDark = true

    var body: some View {
        let size = Theme.Size.bakeBar
        let tip = size.height + (size.width - size.height) * share
        Capsule()
            .fill(isDark ? Theme.nightVeil : Theme.cream)
            .overlay(alignment: .leading) {
                Capsule().fill(Theme.honey).frame(width: tip)
            }
            .overlay(Capsule().strokeBorder(isDark ? Theme.nightLine : Theme.ink, lineWidth: Theme.Stroke.thin))
            .frame(width: size.width, height: size.height)
            .overlay(alignment: .leading) {
                Image(decorative: Currency.cookies.icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.bakeCookie, height: Theme.Size.bakeCookie)
                    .offset(x: tip - size.height / 2 - Theme.Size.bakeCookie / 2)
            }
            .frame(height: Theme.Size.bakeCookie)
    }
}
