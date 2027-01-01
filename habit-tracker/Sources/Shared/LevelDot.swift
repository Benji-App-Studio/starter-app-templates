import SwiftUI

/// The one chart mark of the app: the size of the dot says how much was done. Nothing due is a small
/// point; due and not done is an empty ring.
struct LevelDot: View {
    /// 0 to 1, or nil when nothing was due.
    let level: Double?
    let ink: Color
    var size: CGFloat = 24
    /// A day that is still to come.
    var isFuture = false

    var body: some View {
        ZStack {
            if let level, !isFuture {
                Circle().strokeBorder(Theme.ghost, lineWidth: 1.5)
                Circle().fill(ink)
                    .frame(width: diameter(level), height: diameter(level))
            } else {
                Circle().fill(Theme.ghost)
                    .frame(width: max(3, size * 0.16), height: max(3, size * 0.16))
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    /// The area grows with the level, so half a day looks like half.
    private func diameter(_ level: Double) -> CGFloat {
        level <= 0 ? 0 : max(size * 0.28, size * level.squareRoot())
    }
}

/// "Done", "Half done"… for VoiceOver.
nonisolated enum LevelWords {
    static func describe(_ level: Double?) -> String {
        guard let level else { return "Nothing due" }
        if level >= 1 { return "Done" }
        return level <= 0 ? "Not done" : level.formatted(.percent.precision(.fractionLength(0))) + " done"
    }
}
