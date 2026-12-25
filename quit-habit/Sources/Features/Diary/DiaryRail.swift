import SwiftUI

/// The line down the left of the Diary with a ring where an entry sits. Drawn behind each row, so
/// it is always as tall as the row.
struct DiaryRail: View {
    /// The ring's colour; nil draws the line alone (day headings).
    var tint: Color?
    var above = true
    var below = true
    /// How far down the row the ring sits: level with the card's first line.
    var nodeCenter = Theme.Size.diaryNodeCenter

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                line.opacity(above ? 1 : 0)
                    .frame(height: nodeCenter)
                line.opacity(below ? 1 : 0)
            }
            if let tint {
                Circle()
                    .fill(Theme.background)
                    .strokeBorder(tint, lineWidth: Theme.Stroke.progress)
                    .frame(width: Theme.Size.timelineNode, height: Theme.Size.timelineNode)
                    .padding(.top, nodeCenter - Theme.Size.timelineNode / 2)
            }
        }
        .frame(width: Theme.Size.timelineRail)
        .frame(maxHeight: .infinity)
        .accessibilityHidden(true)
    }

    private var line: some View {
        Theme.rail.frame(width: Theme.Stroke.selected)
    }
}
