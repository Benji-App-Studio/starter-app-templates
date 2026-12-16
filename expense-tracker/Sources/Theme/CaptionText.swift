import SwiftUI

/// Small uppercase caption: BALANCE, CATEGORY, SPENT, NET WORTH. With a highlight it sits on a soft
/// marker stroke, like a word picked out in a paper planner.
struct CaptionText: View {
    let text: String
    var color: Color = Theme.secondary
    var highlight: Color?

    init(_ text: String, color: Color = Theme.secondary, highlight: Color? = nil) {
        self.text = text
        self.color = color
        self.highlight = highlight
    }

    var body: some View {
        Text(text.uppercased())
            .font(Theme.Typeface.caption)
            .tracking(Theme.tracking * 0.75)
            .foregroundStyle(highlight == nil ? color : Theme.ink)
            .lineLimit(1)
            .padding(.horizontal, highlight == nil ? 0 : Theme.Spacing.xxs)
            .background(alignment: .bottom) {
                if let highlight {
                    Capsule()
                        .fill(highlight)
                        .frame(height: 7)
                        .offset(y: -1)
                        .rotationEffect(.degrees(-1))
                }
            }
    }
}
