import SwiftUI

/// Which page of a pager is showing (a book, by default). More than seven books collapse to a "3 of 12" label.
struct PageDots: View {
    let count: Int
    let index: Int
    var noun = "Book"

    var body: some View {
        Group {
            if count > 7 {
                Text("\(index + 1) of \(count)")
                    .font(Theme.Typeface.label)
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText())
            } else if count > 1 {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(0..<count, id: \.self) { position in
                        Capsule()
                            .fill(position == index ? Theme.accent : Theme.track)
                            .frame(width: position == index ? Theme.Spacing.md : Theme.Spacing.xs, height: Theme.Spacing.xs)
                    }
                }
            }
        }
        .frame(height: Theme.Spacing.md)
        .animation(Motion.quick, value: index)
        .accessibilityElement()
        .accessibilityLabel("\(noun) \(index + 1) of \(count)")
    }
}
