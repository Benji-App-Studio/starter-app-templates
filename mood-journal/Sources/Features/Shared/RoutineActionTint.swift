import SwiftUI

extension RoutineAction {
    /// The pastel tile and glyph colour a task of this kind wears in rows and pickers.
    var tint: (fill: Color, ink: Color) {
        switch self {
        case .mood: (Theme.Tint.sun, Theme.Tint.sunInk)
        case .gratitude: (Theme.Tint.rose, Theme.Tint.roseInk)
        case .anxiety, .breathing: (Theme.Tint.sky, Theme.Tint.skyInk)
        case .worry, .check: (Theme.Tint.sage, Theme.Tint.sageInk)
        case .test: (Theme.plumTint, Theme.plum)
        }
    }
}
