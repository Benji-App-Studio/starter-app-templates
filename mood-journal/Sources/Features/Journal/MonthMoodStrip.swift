import SwiftUI

/// A month's moods as one thin strip: a segment per mood, awful on the left to great on the right
/// like the dial, each as long as that mood's share of the month's days.
struct MonthMoodStrip: View {
    let counts: [Mood: Int]

    var body: some View {
        Canvas { context, size in
            let total = counts.values.reduce(0, +)
            let present = Mood.allCases.filter { (counts[$0] ?? 0) > 0 }
            guard total > 0 else {
                context.fill(Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: size.height / 2), with: .color(Theme.emptyDay))
                return
            }
            let gap = Theme.Size.hairline * 2
            let room = size.width - gap * CGFloat(max(0, present.count - 1))
            var x: CGFloat = 0
            for mood in present {
                let width = max(size.height, room * CGFloat(counts[mood] ?? 0) / CGFloat(total))
                let segment = CGRect(x: x, y: 0, width: min(width, size.width - x), height: size.height)
                context.fill(Path(roundedRect: segment, cornerRadius: size.height / 2), with: .color(Theme.mood(mood)))
                x += width + gap
            }
        }
        .frame(height: Theme.Size.monthStrip)
        .accessibilityHidden(true)
    }
}
