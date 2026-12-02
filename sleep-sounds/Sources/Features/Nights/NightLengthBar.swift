import SwiftUI

/// How long a night played against the longest one in the log, lit in its sounds' hues.
/// Hidden from VoiceOver: the row already says the length.
struct NightLengthBar: View {
    let hues: [UInt32]
    /// 0...1 of the full width.
    let share: Double

    var body: some View {
        Capsule()
            .fill(Theme.hairline)
            .frame(height: Theme.Size.nightBar)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
                    .scaleEffect(x: share, anchor: .leading)
            }
            .accessibilityHidden(true)
    }

    private var colors: [Color] {
        let colors = hues.map { Color(hex: $0) }
        switch colors.count {
        case 0: return [Theme.accent, Theme.accent]
        case 1: return colors + colors
        default: return colors
        }
    }
}
