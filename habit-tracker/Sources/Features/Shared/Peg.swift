import SwiftUI

/// One hole on the board and, when the habit was done, the peg in it. Drawn on a plain key or on a
/// done key filled with the accent (`onAccent`), where the colors flip so the pegs still read.
struct Peg: View {
    let state: PegState
    var onAccent = false
    /// Today, outlined in the streak color (the Progress board, like the year grid).
    var isToday = false
    /// A seated peg casts the board's short shadow (Progress board only; key pegs are too small).
    var isRaised = false

    var body: some View {
        ZStack {
            switch state {
            case .done:
                Circle()
                    .fill(onAccent ? Theme.onAccent : Theme.accent)
                    .shadow(color: isRaised ? Theme.keyShadow : .clear, radius: Theme.Shadow.pegRadius, y: Theme.Shadow.pegY)
            case .missed:
                Circle()
                    .fill(onAccent ? Color.clear : Theme.sunken)
                    .strokeBorder(onAccent ? Theme.onAccentTrack : Theme.muted, lineWidth: Theme.Line.mark)
            case .pending:
                Circle()
                    .fill(Theme.sunken)
                    // On the Progress board today already has its streak-colored outline.
                    .strokeBorder(isToday ? Theme.track : Theme.accent, lineWidth: Theme.Line.mark)
            case .upcoming:
                Circle()
                    .fill(onAccent ? Theme.onAccentSocket : Theme.sunken)
                    .strokeBorder(onAccent ? Color.clear : Theme.track, style: StrokeStyle(lineWidth: Theme.Line.hairline))
            case .off:
                Circle()
                    .fill(onAccent ? Theme.onAccentSocket : Theme.track)
                    .scaleEffect(Theme.Size.pinholeRatio)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .padding(isToday ? Theme.Line.mark : 0)
        .overlay {
            if isToday {
                Circle().strokeBorder(Theme.streak, lineWidth: Theme.Line.mark)
            }
        }
    }
}
