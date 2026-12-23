import CoreGraphics
import Foundation
import Observation

/// The page being colored: line work on top, paint underneath, and everything a finger can do to
/// it. Views read `paintImage`, `strokeImage` and the tool state; the touch surface calls
/// `fill`, the stroke methods, `undo` and `redo`.
@Observable
final class CanvasEngine {
    /// Pixels along each edge of a page.
    static let side = 1536

    let ink: InkLayer
    @ObservationIgnored private let paint: PaintLayer
    @ObservationIgnored private let stroke: PaintLayer
    @ObservationIgnored private let mask: UnsafeMutablePointer<UInt8>
    @ObservationIgnored private var history = UndoHistory()
    @ObservationIgnored private var painter: StrokePainter?
    @ObservationIgnored private var strokeBox: CGRect?
    @ObservationIgnored private var strokeClipped = false

    /// The committed paint. Replaced after every fill, stroke, undo and redo.
    private(set) var paintImage: CGImage?
    /// The stroke under the finger, shown over the paint at `strokeOpacity` until it lands.
    private(set) var strokeImage: CGImage?
    private(set) var strokeOpacity: Double = 1
    private(set) var canUndo = false
    private(set) var canRedo = false
    /// Counts fills that landed, for the fill haptic.
    private(set) var fills = 0
    /// Where the last fill landed, in page pixels, for the ripple.
    private(set) var lastFillPoint = CGPoint.zero
    /// Counts strokes that landed.
    private(set) var strokes = 0
    /// Counts undo and redo steps taken.
    private(set) var rewinds = 0
    /// True once anything changed since the last save.
    private(set) var isDirty = false

    var tool: CanvasTool = .fill
    var color: Paint
    var brush: BrushKind = .marker
    /// Slider positions, 0 to 1.
    var brushSize = BrushKind.marker.defaultSize
    var brushOpacity = BrushKind.marker.defaultOpacity
    var lineMode: LineMode = .freehand
    var outline: Paint = .black {
        didSet { if outline != oldValue { isDirty = true } }
    }

    init?(ink: InkLayer, color: Paint, existingPaint: CGImage? = nil) {
        guard let paint = PaintLayer(side: Self.side), let stroke = PaintLayer(side: Self.side) else { return nil }
        self.ink = ink
        self.paint = paint
        self.stroke = stroke
        self.color = color
        mask = .allocate(capacity: Self.side * Self.side)
        mask.initialize(repeating: 0, count: Self.side * Self.side)
        if let existingPaint { paint.draw(existingPaint) }
        paintImage = paint.makeImage()
    }

    isolated deinit {
        mask.deallocate()
    }

    /// Brush width in page pixels for the current brush and size.
    var brushWidth: CGFloat {
        let base = 10 + brushSize * 190
        if tool == .eraser { return base }
        return brush == .pencil ? base * 0.3 : base
    }

    func pick(_ kind: BrushKind) {
        brush = kind
        brushSize = kind.defaultSize
        brushOpacity = kind.defaultOpacity
    }

    // MARK: Fill

    /// Fills the area under a point in page coordinates. False when the tap hit nothing fillable.
    @discardableResult
    func fill(at point: CGPoint) -> Bool {
        guard fillArea(x: Int(point.x), y: Int(point.y), paint: color, records: true) else { return false }
        paintImage = paint.makeImage()
        lastFillPoint = point
        fills += 1
        return true
    }

    /// Fills without touching the undo list or the picture views read. Used to build sample works.
    @discardableResult
    func fillArea(x: Int, y: Int, paint color: Paint, records: Bool) -> Bool {
        guard let start = ink.nearestOpen(x: x, y: y),
              let area = FloodFill.area(ink: ink, x: start.x, y: start.y, mask: mask) else { return false }
        let box = FloodFill.growUnderLines(ink: ink, mask: mask, box: area)
        if records { record(box) }
        let red = UInt8((color.hex >> 16) & 0xFF)
        let green = UInt8((color.hex >> 8) & 0xFF)
        let blue = UInt8(color.hex & 0xFF)
        let side = Self.side
        for row in box.minY...box.maxY {
            let maskRow = mask + row * side
            let pixels = paint.data + row * paint.bytesPerRow
            for column in box.minX...box.maxX where maskRow[column] != 0 {
                let pixel = pixels + column * 4
                pixel[0] = red
                pixel[1] = green
                pixel[2] = blue
                pixel[3] = 255
                maskRow[column] = 0
            }
        }
        isDirty = true
        return true
    }

    /// True when the pixel has paint on it already.
    func isPainted(x: Int, y: Int) -> Bool {
        paint.data[y * paint.bytesPerRow + x * 4 + 3] != 0
    }

    /// Call after a run of `fillArea` to show the result.
    func refresh() {
        paintImage = paint.makeImage()
    }

    // MARK: Strokes

    func beginStroke(at point: CGPoint) {
        guard tool != .fill else { return }
        cancelStroke()
        let erasing = tool == .eraser
        stroke.context.saveGState()
        strokeClipped = true
        if lineMode == .automatic, let clip = areaMask(at: point) {
            stroke.clip(to: clip)
        }
        var painter = StrokePainter(
            kind: erasing ? .marker : brush,
            paint: erasing ? .white : color,
            width: brushWidth,
            start: point
        )
        strokeOpacity = erasing ? 1 : brushOpacity
        strokeBox = painter.begin(in: stroke.context)
        self.painter = painter
        strokeImage = stroke.makeImage()
    }

    func continueStroke(to point: CGPoint) {
        guard var painter else { return }
        let dirty = painter.move(to: point, in: stroke.context)
        self.painter = painter
        strokeBox = strokeBox?.union(dirty) ?? dirty
        strokeImage = stroke.makeImage()
    }

    func endStroke() {
        guard var painter else { return }
        let dirty = painter.finish(in: stroke.context)
        let box = (strokeBox?.union(dirty) ?? dirty)
        releaseStrokeClip()
        self.painter = nil
        defer {
            stroke.clear()
            strokeImage = nil
            strokeBox = nil
        }
        guard let pixels = PixelRect(box).expanded(by: 2).clamped(toSide: Self.side),
              let image = stroke.makeImage() else { return }
        record(pixels)
        if tool == .eraser {
            paint.draw(image, blendMode: .destinationOut)
        } else {
            paint.draw(image, alpha: strokeOpacity)
        }
        paintImage = paint.makeImage()
        isDirty = true
        strokes += 1
    }

    /// Drops the stroke under the finger, for when a second finger lands to zoom.
    func cancelStroke() {
        guard painter != nil else { return }
        releaseStrokeClip()
        painter = nil
        stroke.clear()
        strokeImage = nil
        strokeBox = nil
    }

    private func releaseStrokeClip() {
        if strokeClipped {
            stroke.context.restoreGState()
            strokeClipped = false
        }
    }

    /// A mask picture of the area around a point, for keeping a stroke inside the lines.
    private func areaMask(at point: CGPoint) -> CGImage? {
        let side = Self.side
        guard let start = ink.nearestOpen(x: Int(point.x), y: Int(point.y)),
              let area = FloodFill.area(ink: ink, x: start.x, y: start.y, mask: mask) else { return nil }
        let box = FloodFill.growUnderLines(ink: ink, mask: mask, box: area)
        var bytes = Data(count: side * side)
        bytes.withUnsafeMutableBytes { raw in
            guard let out = raw.bindMemory(to: UInt8.self).baseAddress else { return }
            for row in box.minY...box.maxY {
                let maskRow = mask + row * side
                let outRow = out + row * side
                for column in box.minX...box.maxX where maskRow[column] != 0 {
                    outRow[column] = 255
                    maskRow[column] = 0
                }
            }
        }
        guard let provider = CGDataProvider(data: bytes as CFData) else { return nil }
        return CGImage(
            width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: side,
            space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
            provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent
        )
    }

    // MARK: Undo

    func undo() {
        guard let entry = history.popUndo() else { return }
        history.pushRedo(UndoEntry(rect: entry.rect, bytes: paint.bytes(in: entry.rect)))
        paint.restore(entry.bytes, in: entry.rect)
        afterRewind()
    }

    func redo() {
        guard let entry = history.popRedo() else { return }
        history.pushUndoKeepingRedo(UndoEntry(rect: entry.rect, bytes: paint.bytes(in: entry.rect)))
        paint.restore(entry.bytes, in: entry.rect)
        afterRewind()
    }

    private func afterRewind() {
        paintImage = paint.makeImage()
        canUndo = history.canUndo
        canRedo = history.canRedo
        isDirty = true
        rewinds += 1
    }

    private func record(_ rect: PixelRect) {
        history.record(UndoEntry(rect: rect, bytes: paint.bytes(in: rect)))
        canUndo = history.canUndo
        canRedo = history.canRedo
    }

    // MARK: Reading the page

    /// The color under a point: paint if there is any, otherwise the paper or the line.
    func sample(at point: CGPoint) -> Paint? {
        let x = Int(point.x)
        let y = Int(point.y)
        guard x >= 0, y >= 0, x < Self.side, y < Self.side else { return nil }
        if !ink.isOpen(x: x, y: y) { return outline }
        return paint.paint(atX: x, y: y) ?? .white
    }

    /// The finished picture: paper, paint, then the line work in the outline color.
    func composite(side: Int = CanvasEngine.side) -> CGImage? {
        PageCompositor.image(paint: paint.makeImage(), inkMask: ink.maskImage, outline: outline, side: side)
    }

    /// The paint alone, with transparency, for saving.
    func paintSnapshot() -> CGImage? {
        paint.makeImage()
    }

    func markSaved() {
        isDirty = false
    }

    /// Makes the next close save the page even if nothing was painted (a fresh import).
    func markDirty() {
        isDirty = true
    }
}
