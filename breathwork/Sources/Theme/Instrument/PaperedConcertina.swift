import SwiftUI

/// The concertina with its paper. When the paper changes, the new one runs over the folds from left
/// to right.
struct PaperedConcertina: View {
    let level: Double
    let paper: BellowsPaper
    var lit: Double?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown: BellowsPaper?
    @State private var old: BellowsPaper?
    @State private var change = 1.0

    /// Almost closed: how it lies on the table.
    static let rest = 0.16

    var body: some View {
        Concertina(level: level, paper: shown ?? paper, oldPaper: old, change: change, lit: lit)
            .onChange(of: paper, initial: true) { before, now in
                old = shown == nil ? nil : before
                shown = now
                guard old != nil, old != now, !reduceMotion else { return change = 1 }
                change = 0
                withAnimation(Motion.paper) { change = 1 }
            }
    }
}
