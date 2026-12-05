import SwiftUI

/// A day's slot on a calendar: the book read that day, or a dashed outline.
struct DayCover: View {
    let book: Book?
    let width: CGFloat

    var body: some View {
        if let book {
            BookCover(book: book, width: width)
        } else {
            RoundedRectangle(cornerRadius: Theme.Radius.small / 2)
                .strokeBorder(Theme.track, style: StrokeStyle(lineWidth: Theme.Stroke.hairline, dash: [3, 3]))
                .frame(width: width, height: width / Theme.coverRatio)
                .accessibilityHidden(true)
        }
    }
}
