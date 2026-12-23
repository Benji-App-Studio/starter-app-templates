import SwiftUI

/// A centred headline with one phrase in the accent colour, such as "Welcome to **Brightwit**".
/// The phrase is part of the same text, so it wraps with the rest and VoiceOver reads it as one.
struct AccentHeadline: View {
    var lead = ""
    let accent: String
    var tail = ""
    var font: Font = Theme.Typeface.hero
    var color: Color = Theme.accent

    var body: some View {
        Text("\(lead)\(Text(accent).foregroundStyle(color))\(tail)")
            .font(font)
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}
