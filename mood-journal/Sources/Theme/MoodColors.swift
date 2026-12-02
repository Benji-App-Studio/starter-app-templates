import SwiftUI

/// Mood colors, the screen washes and the face's ink, all mixed from `Theme.Hex`.
extension Theme {
    static func mood(_ mood: Mood) -> Color {
        Color(light: Hex.moodLight[mood.index], dark: Hex.moodDark[mood.index])
    }

    /// A continuous color along the scale, so the face changes hue as it is dragged (0 awful, 1 great).
    static func mood(at progress: Double) -> Color {
        Color(light: blend(Hex.moodLight, at: progress), dark: blend(Hex.moodDark, at: progress))
    }

    /// The eyes and mouth: the face color darkened toward a warm near-black.
    static func faceInk(at progress: Double) -> Color {
        Color(
            light: blend(Hex.moodLight, at: progress).mixed(with: Hex.shade, amount: Hex.faceInk),
            dark: blend(Hex.moodDark, at: progress).mixed(with: Hex.shade, amount: Hex.faceInk)
        )
    }

    /// The paper with a faint wash of a mood. No mood is the plain paper.
    static func wash(_ mood: Mood?) -> Color {
        guard let mood else { return paper }
        return Color(
            light: Hex.paperLight.mixed(with: Hex.moodLight[mood.index], amount: Hex.washLight),
            dark: Hex.paperDark.mixed(with: Hex.moodDark[mood.index], amount: Hex.washDark)
        )
    }

    /// The translucent body of a watercolour dab in a mood's colour.
    static func dabFill(_ mood: Mood) -> Color {
        Color(light: Hex.moodLight[mood.index], dark: Hex.moodDark[mood.index], lightAlpha: Hex.dabLight, darkAlpha: Hex.dabDark)
    }

    /// The pooled edge of a dab, where the pigment gathers as it dries.
    static func dabEdge(_ mood: Mood) -> Color {
        Color(light: Hex.moodLight[mood.index], dark: Hex.moodDark[mood.index], lightAlpha: Hex.dabEdgeLight, darkAlpha: Hex.dabEdgeDark)
    }

    private static func blend(_ stops: [UInt32], at progress: Double) -> UInt32 {
        let position = Swift.min(1, Swift.max(0, progress)) * Double(stops.count - 1)
        let lower = Int(position.rounded(.down))
        let upper = Swift.min(stops.count - 1, lower + 1)
        return stops[lower].mixed(with: stops[upper], amount: position - Double(lower))
    }
}
