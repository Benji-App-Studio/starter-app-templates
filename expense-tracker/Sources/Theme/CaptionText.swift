import SwiftUI

/// Small uppercase caption: BALANCE, CATEGORY, SPENT, NET WORTH.
struct CaptionText: View {
    let text: String
    var color: Color = Theme.secondary

    init(_ text: String, color: Color = Theme.secondary) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased())
            .font(Theme.Typeface.caption)
            .tracking(Theme.tracking * 0.75)
            .foregroundStyle(color)
            .lineLimit(1)
    }
}
