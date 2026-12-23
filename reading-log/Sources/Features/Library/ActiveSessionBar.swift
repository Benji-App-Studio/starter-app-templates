import SwiftUI

/// A session is being timed: the book, the running clock and a way back to the timer.
struct ActiveSessionBar: View {
    let session: ActiveSession
    let book: Book
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                BookCover(book: book, width: Theme.Size.thumbCoverWidth)
                VStack(alignment: .leading, spacing: 0) {
                    Text(session.isRunning ? "Reading now" : "Session paused")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.onNightMuted)
                    Text(book.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onNight)
                        .lineLimit(1)
                }
                Spacer(minLength: Theme.Spacing.xs)
                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    Text(ReadingFormat.clock(Int(session.elapsed(at: timeline.date))))
                        .font(Theme.Typeface.headline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.onNight)
                }
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.onNightMuted)
            }
            .padding(Theme.Spacing.sm)
            .background(Theme.night, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityLabel("Open the reading session for \(book.title)")
    }
}
