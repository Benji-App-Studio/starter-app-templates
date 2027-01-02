import Foundation

/// Where the candle and its flame are in one frame. The painters and the finger use the same numbers.
struct CandlePlace {
    let x: CGFloat
    /// The top of the dish, where the wax begins.
    let base: CGFloat
    let hour: CGFloat
    let width: CGFloat
    /// The top of the wax.
    let top: CGFloat
    let wick: CGPoint

    init(_ frame: CandleFrame, _ layout: TableLayout) {
        hour = layout.hour(frame.panel)
        width = max(5, layout.candleWidth * (0.09 + 0.91 * frame.thickness)) * (1 - 0.18 * frame.panel)
        x = layout.candleX + frame.aside * (layout.candleX + 110)
        // While it is made it hangs over the pot, and goes down into it.
        let hang = frame.pot * (-44 + frame.dip * 128)
        base = layout.base(frame.panel) - 7 + hang
        top = base - frame.left * hour
        wick = CGPoint(x: x, y: top - 11)
    }
}
