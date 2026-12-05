import SwiftUI

/// "When did you **wake up**?": a title whose key words take the live tint, like the reference.
struct HighlightTitle: View {
    let before: String
    let highlight: String
    var after: String = ""
    var font: Font = Theme.Typeface.title
    var color: Color = Theme.ink

    var body: some View {
        Text("\(Text(before).foregroundStyle(color))\(Text(highlight).foregroundStyle(.tint))\(Text(after).foregroundStyle(color))")
            .font(font)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}
