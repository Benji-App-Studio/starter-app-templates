import Foundation

/// Colors a page the way a patient person would: area by area, each with a paint from one palette.
/// Only used to build sample works.
enum AutoColorist {
    static func color(_ engine: CanvasEngine, with palette: ColorPalette, coverage: Double, seed: UInt64) {
        var jitter = Jitter(seed: seed &* 0x9E37_79B9 &+ 17)
        let side = CanvasEngine.side
        // The paper around the subject gets the palette's palest paint, lightened further.
        let pale = palette.paints.max { $0.luminance < $1.luminance } ?? .white
        engine.fillArea(x: 3, y: 3, paint: pale.mixed(with: .white, amount: 0.7), records: false)

        let step = 22
        let lastRow = Int(Double(side) * min(max(coverage, 0), 1))
        var y = step / 2
        while y < lastRow {
            var x = step / 2
            while x < side {
                if engine.ink.isOpen(x: x, y: y), !engine.isPainted(x: x, y: y) {
                    let paint = palette.paints[Int(jitter.unit() * CGFloat(palette.paints.count)) % palette.paints.count]
                    engine.fillArea(x: x, y: y, paint: paint, records: false)
                }
                x += step
            }
            y += step
        }
        engine.refresh()
    }
}
