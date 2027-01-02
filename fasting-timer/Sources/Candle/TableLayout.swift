import Foundation

/// Where things stand in the kitchen. `panel` is 0 when the whole screen is the table, and 1 when a page lies on the
/// table and only the upper part is seen (the first start, the plans).
struct TableLayout: Equatable {
    let size: CGSize
    let safeTop: CGFloat
    let safeBottom: CGFloat

    /// From the lower edge of the screen to the lower edge of the tab bar.
    var barLift: CGFloat { max(safeBottom - 6, 12) }
    /// Tab bar, button and the room around them.
    var foot: CGFloat { barLift + Theme.Size.tabBar + Theme.Size.button + 26 }
    private var tableTop: CGFloat { size.height - foot - 92 }
    private var panelTop: CGFloat { safeTop + min(228, size.height * 0.25) }
    /// Where a page that lies on the table begins.
    var panelEdge: CGFloat { panelTop + 46 }

    /// The far edge of the table.
    func table(_ panel: Double) -> CGFloat { Self.mix(tableTop, panelTop, panel) }
    /// Where the candle stands.
    func base(_ panel: Double) -> CGFloat { table(panel) + Self.mix(40, 24, panel) }

    /// The height of one hour: the longest candle, 23 hours, still fits under the words.
    func hour(_ panel: Double) -> CGFloat {
        let top = Self.mix(safeTop + 172, safeTop + 14, panel)
        return max(4, (base(panel) - top - 52) / 23)
    }

    var candleX: CGFloat { size.width * 0.365 }
    var candleWidth: CGFloat { min(58, size.width * 0.14) }
    var pipX: CGFloat { size.width * 0.75 }
    func pipSize(_ panel: Double) -> CGFloat {
        Self.mix(min(size.width * 0.74, (tableTop - safeTop) * 0.56), min(size.width * 0.62, (panelTop - safeTop) * 1.16), panel)
    }

    static func mix(_ a: CGFloat, _ b: CGFloat, _ t: Double) -> CGFloat { a + (b - a) * t }
}
