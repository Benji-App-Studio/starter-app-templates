import SwiftUI

/// A day as a dab of paint. A written day is a translucent wash of its mood with a stronger pooled
/// edge; a day still blank is a dashed outline waiting to be filled; a day still to come is a
/// faint patch. Whatever the caller puts inside (a day number, a plus) sits on top.
struct DayDab<Content: View>: View {
    let mood: Mood?
    let seed: Int
    var isFuture = false
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            let shape = DabShape(seed: seed)
            if let mood {
                shape.fill(Theme.dabFill(mood))
                shape.stroke(Theme.dabEdge(mood), lineWidth: Theme.Size.dabEdge)
            } else if isFuture {
                shape.fill(Theme.emptyDay)
            } else {
                shape.stroke(Theme.muted, style: StrokeStyle(lineWidth: Theme.Size.dabEdge, dash: Theme.Size.dabDash))
            }
            content
        }
    }
}

extension DayDab where Content == EmptyView {
    init(mood: Mood?, seed: Int, isFuture: Bool = false) {
        self.init(mood: mood, seed: seed, isFuture: isFuture) { EmptyView() }
    }
}
