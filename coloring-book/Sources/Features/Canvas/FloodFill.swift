import Foundation

/// Finds the area of a page a tap landed in. Works on the ink layer's grey bytes with a scanline
/// fill, four-connected, the same rule the bundled pages were checked with.
enum FloodFill {
    /// Marks the area around (x, y) with 1 in `mask` (one byte per pixel, zero where unused) and
    /// returns the box it covers, or nil when the start is not fillable.
    static func area(ink: InkLayer, x: Int, y: Int, mask: UnsafeMutablePointer<UInt8>) -> PixelRect? {
        let side = ink.side
        let gray = ink.gray
        let threshold = InkLayer.openThreshold
        guard x >= 0, y >= 0, x < side, y < side, gray[y * side + x] >= threshold else { return nil }

        var box = PixelRect(minX: x, minY: y, maxX: x, maxY: y)
        var stack = ContiguousArray<Int>()
        stack.reserveCapacity(4096)
        stack.append(y * side + x)

        while let start = stack.popLast() {
            if mask[start] != 0 { continue }
            let row = start / side
            let rowStart = row * side
            var left = start
            while left > rowStart, gray[left - 1] >= threshold, mask[left - 1] == 0 { left -= 1 }
            var right = start
            let rowEnd = rowStart + side - 1
            while right < rowEnd, gray[right + 1] >= threshold, mask[right + 1] == 0 { right += 1 }
            (mask + left).update(repeating: 1, count: right - left + 1)

            box.minX = min(box.minX, left - rowStart)
            box.maxX = max(box.maxX, right - rowStart)
            box.minY = min(box.minY, row)
            box.maxY = max(box.maxY, row)

            if row > 0 { pushRuns(from: left - side, to: right - side, gray: gray, mask: mask, threshold: threshold, into: &stack) }
            if row < side - 1 { pushRuns(from: left + side, to: right + side, gray: gray, mask: mask, threshold: threshold, into: &stack) }
        }
        return box
    }

    /// Lets the marked area reach a couple of pixels under the lines around it, so no pale rim
    /// shows between the paint and the soft edge of a line. Returns the wider box.
    static func growUnderLines(ink: InkLayer, mask: UnsafeMutablePointer<UInt8>, box: PixelRect, pixels: Int = 2) -> PixelRect {
        let side = ink.side
        let gray = ink.gray
        let threshold = InkLayer.openThreshold
        var current = box
        for _ in 0..<pixels {
            guard let wider = current.expanded(by: 1).clamped(toSide: side) else { break }
            for y in wider.minY...wider.maxY {
                let rowStart = y * side
                for x in wider.minX...wider.maxX {
                    let index = rowStart + x
                    if mask[index] != 0 || gray[index] >= threshold { continue }
                    let touches = (x > 0 && mask[index - 1] == 1)
                        || (x < side - 1 && mask[index + 1] == 1)
                        || (y > 0 && mask[index - side] == 1)
                        || (y < side - 1 && mask[index + side] == 1)
                    if touches { mask[index] = 2 }
                }
            }
            for y in wider.minY...wider.maxY {
                let rowStart = y * side
                for x in wider.minX...wider.maxX where mask[rowStart + x] == 2 {
                    mask[rowStart + x] = 1
                }
            }
            current = wider
        }
        return current
    }

    private static func pushRuns(
        from: Int, to: Int, gray: UnsafeMutablePointer<UInt8>, mask: UnsafeMutablePointer<UInt8>,
        threshold: UInt8, into stack: inout ContiguousArray<Int>
    ) {
        var inRun = false
        var index = from
        while index <= to {
            let open = gray[index] >= threshold && mask[index] == 0
            if open && !inRun { stack.append(index) }
            inRun = open
            index += 1
        }
    }
}
