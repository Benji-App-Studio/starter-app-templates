import SwiftUI

/// A small uppercase label over a group ("TOOL", "GAME", "COURSE 1").
struct Overline: View {
    let text: String
    var color: Color = Theme.muted

    var body: some View {
        Text(text.uppercased())
            .font(Theme.Typeface.overline)
            .kerning(0.6)
            .foregroundStyle(color)
    }
}
